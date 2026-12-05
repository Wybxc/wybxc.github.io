#import "/templates/post.typ": post
#show: post.with(
  title: "Translating a Haskell Pretty Printer to Rust",
  pubDate: datetime(year: 2026, month: 12, day: 4),
  draft: true,
)

= Translating a Haskell Pretty Printer to Rust

In July 2024, I wrote #link("https://crates.io/crates/elegance")[elegance], a language-independent pretty printer implemented in Rust. It features an Oppen-style streaming API that takes printing instructions and produces formatted text without constructing an intermediate representation of the entire document.

I first encountered Oppen's algorithm#cite(<oppenPrettyprinting1980>) while working with rustc's internal pretty printer.#footnote[
  Check out my #link("https://blog.wybxc.cc/blog/pretty-printer-rustc/")[previous blog post] for more about Oppen's algorithm and the interface used in rustc.
] I particularly liked its imperative interface, which allowed me to print a syntax tree simply by traversing it and issuing instructions to the printer. Having failed to find a standalone library with the interface I wanted, I decided to build one myself. After digging through several implementations and papers on pretty printing, I stumbled upon Swierstra and Chitil's _Linear, Bounded, Functional Pretty-Printing_,#cite(<swierstraLinearBoundedFunctional2009>) and made a rather unusual choice: I would translate a Haskell pretty printer to Rust!

In retrospect, the translation itself is perhaps more interesting than the pretty printer. The Haskell implementation makes extensive use of higher-order functions, yet most of them are nowhere to be found in the resulting Rust program. In this post, I would like to reconstruct the translation, using some theory that I did not have at hand when I originally wrote the code. Rather than recounting the exact steps I took, we will try to derive the implementation through _program calculation_: rewriting programs into different forms while reasoning about their semantics.

Here's the interesting part: even though we are building an imperative program in Rust, functional programming will serve as our blueprint.

== Two Interfaces for Pretty Printing

To provide some context for readers unfamiliar with pretty printing, the main task of a pretty printer is to decide where to break lines and how to indent them. Oppen's algorithm takes as input a sequence of tokens describing a document, including text, potential line breaks, and delimiters marking the beginning and end of groups. It processes these tokens incrementally, producing output as soon as enough information becomes available to make a layout decision. The following Rust trait gives an idea of the interface:

```rust
trait PrettyPrinter {
    fn new(line_width: usize) -> Self;
    fn scan_text(&mut self, text: &str);
    fn scan_space(&mut self, size: usize);
    fn scan_begin(&mut self, indent: usize);
    fn scan_end(&mut self);
    fn finish(self) -> String;
}
```

Although Oppen's approach was imperative, it inspired a number of functional pretty-printing libraries, most notably those of Hughes#cite(<hughesDesignPrettyprintingLibrary1995>) and Wadler.#cite(<wadlerPrettierPrinter2003>) Instead of issuing printing instructions one by one, we construct a document using combinators and subsequently render it with a pretty printer. To see this in action, let's consider how we would pretty-print an S-expression:

```haskell
data SExp = Atom String | List [SExp]

ppSExp :: SExp -> Doc
ppSExp (Atom x) = text x
ppSExp (List xs) =
    group (nest 1 (text "(" <> go xs <> text ")"))
  where
    go []     = nil
    go [x]    = ppSExp x
    go (x:xs) = ppSExp x <> line <> go xs

printSExp :: SExp -> String
printSExp s = pretty 80 (ppSExp s)
```

Here, `line` represents a potential line break. If a group fits on the current line, its contents are laid out horizontally, with each `line` rendered as a space. Otherwise, its immediate line breaks are rendered as newlines, while nested groups can make their own layout decisions. The `nest` combinator specifies how much additional indentation should be applied.

Wadler's approach is quite influential, serving as the basis for libraries such as Haskell's #link("https://hackage.haskell.org/package/prettyprinter")[prettyprinter] and Rust's #link("https://crates.io/crates/pretty")[pretty] crate. Given this prevalence, why did I prefer Oppen's interface? One reason is that constructing an intermediate document tree introduces additional memory management decisions in Rust. The `pretty` crate, for instance, offers several allocation strategies, including arena allocation, `Box`, and `Rc`. Oppen's streaming interface allows us to sidestep much of this complexity: we can issue printing instructions directly as we traverse the data structure we wish to print.#footnote[
  This is a difference between particular interfaces and implementations, not a fundamental limitation of document combinators. As we will see, a document does not have to be represented by a tree.
]

Interestingly, Swierstra and Chitil's implementation combines the two approaches. It implements Oppen's algorithm behind a Wadler-style combinator interface, but its documents are not represented by intermediate trees. They are represented by functions.

So, can we take this functional implementation and recover the imperative interface?

== From Haskell to Rust

The heart of the Haskell algorithm, presented in Section 3.3 of the paper, looks like this:#footnote[
  I have renamed the paper's `Cont` to `Doc`, and use ordinary function names for the double-ended queue operations. `Position` measures the scanner's progress in terms of hypothetical horizontal widths, whereas `Remaining` measures the available space in the actual output.
]

```haskell
type Indent = Int
type Width = Int
type Position = Int
type Remaining = Int
type Horizontal = Bool

type Out = Remaining -> String
type OutGroup = Horizontal -> Out -> Out

type Dq = DeQueue (Position, OutGroup)
type TreeCont = Position -> Dq -> Out
type Doc = (Indent, Width) -> TreeCont -> TreeCont
```

Hmm, this looks a bit complex. Let's break it down.

The algorithm distinguishes between two processes: scanning the document and producing the output. When the scanner encounters a piece of text, it may not yet know how the surrounding group should be laid out. Instead of printing the text immediately, it constructs a function that will print it once the layout decision becomes available. Such functions are represented by `OutGroup`, and the algorithm keeps them in a double-ended queue, together with the starting positions of their respective groups. Meanwhile, `TreeCont` represents the scanning computation that remains to be done.

The document combinators themselves are rather concise:

```haskell
nil iw = id

(dl <> dr) iw = dl iw . dr iw

nest j d (i, w) = d (i + j, w)

group d iw = \c p dq ->
    d iw (leave c) p
        (dq `append` (p, \h k -> k))

pretty w d =
    d (0, w) (\p dq r -> "") 0 empty w
```

Here, `append` adds an element to the right end of the queue. We will get to the implementations of `scan` and `leave` shortly. For now, let's see what we can discover simply by unfolding these definitions.

Consider what happens when we print a document constructed using `nest`:

```haskell
  pretty w (nest j d)
= nest j d (0, w) done 0 empty w
= d (j, w) done 0 empty w
```

Here, `done` is the terminating continuation, `\p dq r -> ""`. We would like to express the last line as another call to `pretty`, but `pretty` does not allow us to specify an initial indentation. The trick is to generalize the function by replacing its fixed arguments with parameters. Let's call the generalized function `pretty'`:

```haskell
pretty' d i w = d (i, w)

pretty w d =
    pretty' d 0 w done 0 empty w
```

Now the derivation works nicely:

```haskell
  pretty' (nest j d) i w
= nest j d (i, w)
= d (i + j, w)
= pretty' d (i + j) w
```

We can do the same for concatenation:

```haskell
  pretty' (dl <> dr) i w c
= dl (i, w) (dr (i, w) c)
= pretty' dl i w (pretty' dr i w c)
```

And for groups:

```haskell
  pretty' (group d) i w c p dq
= pretty' d i w (leave c) p
    (dq `append` (p, \h k -> k))
```

These equations already tell us quite a lot about the interface we want. Nesting corresponds to changing the indentation under which a document is printed. Concatenation corresponds to printing one document after another. A group corresponds to adding an initially empty printing function to the queue, processing the contents of the group, and performing `leave` afterwards.

This is the idea behind fusing the document-producing combinators with their consumer, `pretty`.#footnote[
  This is fusion in a fairly broad sense. The original algorithm already avoids constructing a document tree, and its explicit scheduling does not depend on lazy evaluation. What we are trying to remove is the remaining functional representation of the document.
] However, we have not really solved the difficult part of the translation yet. Our `pretty'` is still a higher-order function, and concatenation is still expressed through function composition. In particular, the group equation places `leave c` in the continuation of `d`, whereas the imperative interface we want looks more like this:

```rust
pp.scan_begin(indent);
print_contents(pp);
pp.scan_end();
```

In Rust, we would like the printing computation to return normally, so that we can perform the end operation afterwards. Can we make the Haskell program do the same?

== Recovering Direct Style

The pattern we have just encountered is characteristic of _continuation-passing style_ (CPS). Instead of returning a result to its caller, a function receives another function, called a continuation, describing what should happen to that result. For instance, an ordinary computation such as

```haskell
let y = f x
in g y
```

can be expressed in CPS as

```haskell
fCPS x (\y -> gCPS y c)
```

This gives us a way to proceed with the translation: rather than finding a representation for the continuation, we can try to recover the original control flow. The conversion from continuation-passing style back to direct style has been studied extensively by Olivier Danvy.#cite(<danvyBackToDirectStyle1994>) In our case, the question is whether the original printing functions can be made to return instead of calling their continuations.

Let's look at the `scan` function. When the queue is empty, the incoming element can be printed immediately:

```haskell
scan l out c p empty =
    out False (c (p + l) empty)
```

The function `out` receives the rest of the scanning computation as its continuation. If it could return normally, `scan` could return normally too. Unfortunately, `OutGroup` is a rather general type:

```haskell
type OutGroup =
    Horizontal -> (Remaining -> String)
               -> Remaining -> String
```

A function of this type could invoke its continuation several times or manipulate the string returned by it. We cannot simply turn every continuation application into a return. But we do not have to deal with arbitrary functions of this type; we only need to deal with the ones constructed by our algorithm.

Consider the printing function for a piece of text:

```haskell
outText t _ c r =
    t ++ c (r - length t)
```

It produces some output and passes the updated remaining space to its continuation. Instead of accepting a continuation, it could simply return these two values:

```haskell
printText t _ r =
    (t, r - length t)
```

Similarly, the printing function for a line break can be written as

```haskell
printLine i w h r =
    if h then (" ", r - 1)
         else ('\n' : replicate i ' ', w - i)
```

This suggests another representation for printing computations:

```haskell
type Print =
    Horizontal -> Remaining -> (String, Remaining)
```

What we are looking for is a corresponding function `f :: Print` for each `g :: OutGroup` constructed by the algorithm, such that

```haskell
g h c r =
    let (s, r') = f h r
    in s ++ c r'
```

We have already established this property for the elementary printing operations. But the algorithm also constructs new printing functions by composing existing ones. Does the property survive composition?

Suppose `g1` and `g2` have direct-style counterparts `f1` and `f2`, respectively. Their composition in the original representation is

```haskell
g h c r = g1 h (g2 h c) r
```

Unfolding the definitions gives us

```haskell
  g1 h (g2 h c) r

= let (s1, r1) = f1 h r
  in s1 ++ g2 h c r1

= let (s1, r1) = f1 h r
      (s2, r2) = f2 h r1
  in s1 ++ s2 ++ c r2
```

Great! The composition has exactly the same form as its components, so we can define its direct-style counterpart:

```haskell
compose f1 f2 h r =
    let (s1, r1) = f1 h r
        (s2, r2) = f2 h r1
    in (s1 ++ s2, r2)
```

The empty printing function corresponds to producing an empty string and leaving the remaining space unchanged. Nested groups preserve the property as well: they simply select the horizontal or vertical version of a printing computation based on the space available when it is executed. Since these account for the ways in which the algorithm constructs its printing functions, we can use the simpler representation throughout the algorithm.

Interestingly, Chitil had already suggested a similar representation in his earlier technical report, _Pretty Printing with Delimited Continuations_.#cite(<chitilPrettyPrintingDelimitedContinuations2006>) He observed that explicitly returning the partial output and the updated remaining space makes the functional implementation somewhat more cumbersome. In Rust, however, these two operations are rather natural: we can write the partial output to an output sink and update the remaining space in a mutable variable.#footnote[
  Chitil actually uses a difference list rather than a string for the partial output, allowing efficient concatenation. Writing to an output sink serves a similar purpose in our imperative implementation.
]

Now consider `prune`, which checks whether the oldest group in the queue has become too large to fit on the current line. The original implementation, with the queue operations made explicit, is essentially:

```haskell
prune c p empty r = c p empty r

prune c p dq r
    | p > s + r = grp False (prune c p dq') r
    | otherwise = c p dq r
  where
    ((s, grp), dq') = popFront dq
```

The expression `grp False (prune c p dq') r` tells us to print the group vertically and then continue pruning with the updated remaining space. Having recovered direct style for the printing functions, we can rewrite this as ordinary sequential execution. In fact, here is the corresponding implementation from the #link("https://github.com/Wybxc/elegance/blob/50b7fb148ebca9f5da72515a952f851017f55e62/src/core.rs")[first version of elegance]:

```rust
fn prune(&mut self) -> Result<(), R::Error> {
    while self.dq.front().is_some_and(
        |&(s, _)| self.position - s > self.remaining
    ) {
        let (_, grp) = self.dq.pop_front().unwrap();
        self.print_group(grp, false)?;
    }
    Ok(())
}
```

The recursive continuation has turned into a loop, and the final invocation of `c` has turned into a return to the caller. Notice that the loop condition is evaluated again after each printing operation, using the updated remaining space, just as in the original algorithm.

The same reasoning applies to `scan` and `leave`. The scanner's position and queue, together with the printer's remaining space, can become fields of a mutable printer. Concatenation becomes sequential method calls, and leaving a group becomes an operation performed after its contents have been scanned.

We have therefore eliminated `TreeCont` without designing any corresponding data structure. This is a useful lesson when translating higher-order code: before working out how to represent a function, examine how it is applied. If its application can be expressed by the control structures of the target language, an explicit function value may not be necessary at all.

== Finding a Data Structure

Recovering direct style gets us surprisingly far, but it does not eliminate all the functions from the program. Our double-ended queue still contains printing functions, now of the type

```haskell
type Print =
    Horizontal -> Remaining -> (String, Remaining)
```

Unlike the scanning continuations, these functions cannot simply disappear into the caller's control flow. They represent computations that cannot yet be performed, because they depend on layout decisions that have not yet been made. Meanwhile, the scanner must continue processing the document in order to obtain the information needed for those very decisions. If we want to preserve the streaming nature of the algorithm, we must remember the postponed computations somehow.

Rust certainly allows us to store them as boxed closures. However, each time the scanner adds another printing operation to a pending group, we would potentially allocate another closure capturing both the existing function and the new one. Since we have already identified the different ways in which these functions can be constructed, can we find a simpler representation?

There is a classic program transformation for precisely this purpose: _defunctionalization_, introduced by John Reynolds in 1972.#cite(<reynoldsDefinitionalInterpreters1972>) The idea is to replace each possible form of a function value with a data constructor, storing its captured variables as fields. Function application then becomes an ordinary function that pattern-matches on the data representation and executes the corresponding function body.

Our earlier analysis has conveniently done much of the work for us. We know that a printing function can be empty, print a piece of text, print a line break, compose two printing functions, or print a nested group. Applying defunctionalization gives us a data type along these lines:

```rust
enum Print<'a> {
    Empty,
    Text(&'a str),
    Line { indent: usize },
    Compose(Box<Print<'a>>, Box<Print<'a>>),
    Group {
        width: Width,
        body: Box<Print<'a>>,
    },
}
```

We can also simplify some of the captured environments. The line width is constant throughout the lifetime of the printer, so there is no need to store it in each `Line` value. A nested group needs to test whether `p <= s + r`, where `p` and `s` are its ending and starting positions. Since both positions are available when we construct the printing operation, we can calculate their difference immediately and store only the width of the group.

Applying a printing function is now a matter of interpreting this data type. The most interesting cases are the ones corresponding to composition and nested groups:

```rust
match op {
    // ...

    Print::Compose(a, b) => {
        self.print(*a, horizontal)?;
        self.print(*b, horizontal)?;
    }

    Print::Group { width, body } => {
        let fits = width <= self.remaining;
        self.print(*body, fits)?;
    }
}
```

We now have a first-order representation for postponed computations. There is an amusing historical detail here: Chitil had already considered defunctionalizing the pretty-printing algorithm, but found that doing so directly would introduce complicated, mutually recursive data types and make the program harder to read. By recovering direct style first, we have substantially simplified what needs to be represented.

Nevertheless, something about our new data structure still feels unnecessary.

Whenever we scan another element, we extend the existing printing function with another composition. After scanning three elements, we might have constructed a tree like this:

```text
       Compose
       /     \
   Compose    c
    /   \
   a     b
```

But let's unfold the interpretation of these composition nodes:

```text
  print(Compose(Compose(a, b), c))

= print(Compose(a, b)); print(c)

= print(a); print(b); print(c)

= print(a); print(Compose(b, c))

= print(Compose(a, Compose(b, c)))
```

Here, all printing operations are performed under the same layout direction, with the printer state threaded through them. The grouping of the compositions does not matter. Of course, this is nothing more than the associativity of function composition. Similarly, composing any operation with `Empty` does not change its behaviour.

Why, then, should we remember the shape of the tree at all? We can represent a composed printing function as a sequence of elementary printing operations, with the empty sequence representing the identity. This gives us the actual data types used in the original implementation of elegance:

```rust
enum Out<'a> {
    Text(Cow<'a, str>),
    Break { size: usize, indent: usize },
    Group { size: Width, out: OutGroup<'a> },
}

struct OutGroup<'a> {
    outs: Vec<Out<'a>>,
}
```

Composing printing functions has become a vector insertion:

```rust
grp.outs.push(out);
```

And applying a composed printing function has become a loop:

```rust
fn print_group(
    &mut self,
    group: OutGroup<'a>,
    horizontal: bool,
) -> Result<(), R::Error> {
    for out in group.outs {
        self.print(out, horizontal)?;
    }
    Ok(())
}
```

Notice that we have flattened compositions, but not nested groups. A group boundary introduces a new layout decision, whereas a composition boundary merely records how two computations happened to be put together. The former contains information relevant to the execution of the algorithm; the latter does not.

This last step is worth distinguishing from defunctionalization itself. Defunctionalization gives us a data structure that records how the original functions were constructed. We can then exploit algebraic properties of the computations they represent to obtain a more suitable data structure. This is a form of _data refinement_. Jeremy Gibbons discusses this combination of transformations in his particularly illuminating paper _Continuation-Passing Style, Defunctionalization, Accumulations, and Associativity_.#cite(<gibbonsContinuationPassingStyle2022>)

With this representation, we can finally write the scanning function:

```rust
fn scan(
    &mut self,
    length: usize,
    out: Out<'a>,
) -> Result<(), R::Error> {
    self.position += length;

    if let Some((_, grp)) = self.dq.back_mut() {
        grp.outs.push(out);
        self.prune()?;
    } else {
        self.print(out, false)?;
    }

    Ok(())
}
```

The correspondence with the original algorithm is remarkably close. When the queue is empty, we print the incoming element immediately. Otherwise, we extend the printing obligation of the innermost group, and then check whether the outermost group can already be printed. This also explains why the algorithm needs a double-ended queue: new printing operations are added at one end, while groups are examined for early printing at the other.

And there we have it: the core of elegance!#footnote[
  The reconstruction concerns the common algorithmic core rather than the equivalence of the complete implementations. The original elegance implementation also makes additional choices concerning indentation, text ownership, and breakable spaces. It combines grouping and nesting in its interface and does not reproduce all of the paper's normalization machinery.
] The high-level algorithm has barely changed, but its functions have become ordinary control flow and concrete data structures.

== Bringing Functions Back

There is one more thing we can do with our printer. Recall how we originally wanted to describe a document using the imperative interface:

```rust
pp.scan_begin(2);
pp.text("hello")?;
pp.soft_break()?;
pp.text("world")?;
pp.scan_end()?;
```

The begin and end operations form a common pattern, and it would be nice to abstract over the code that goes between them. I had already used similar abstractions when working with rustc's pretty printer. In elegance, this takes the following form:

```rust
pub fn group(
    &mut self,
    indent: isize,
    f: impl FnOnce(&mut Self) -> Result<(), R::Error>,
) -> Result<(), R::Error> {
    self.scan_begin(indent);
    f(self)?;
    self.scan_end()
}
```

We can now translate our original S-expression printer into Rust rather naturally:

```rust
impl SExp {
    fn print<'a, R: Render>(
        &'a self,
        pp: &mut Printer<'a, R>,
    ) -> Result<(), R::Error> {
        match self {
            SExp::Atom(x) => pp.text(x.as_str()),
            SExp::List(xs) => pp.group(1, |pp| {
                pp.text("(")?;
                for (i, x) in xs.iter().enumerate() {
                    if i > 0 {
                        pp.soft_break()?;
                    }
                    x.print(pp)?;
                }
                pp.text(")")
            }),
        }
    }
}
```

Wait, didn't we just spend all this time getting rid of higher-order functions? Why are we introducing another one?

The important difference between this closure and the ones previously stored in the queue is that its code is statically identifiable. The list of S-expressions may be arbitrarily large, and its contents may be entirely unknown at compile time, but the code that traverses it is already available. We could eliminate the higher-order call simply by expanding `group` at its call site. Rust's generic `FnOnce` parameter allows the compiler to specialize the method for the concrete closure type and potentially inline its body.#footnote[
  Monomorphization and inlining are distinct optimizations. The former makes static dispatch possible for concrete closure types; the latter may eliminate the call itself. Captured runtime data may still require storage.
]

This gives us another approach to eliminating higher-order functions. Instead of finding a data representation for a function value, we specialize the program that consumes it. Mitchell and Runciman explore this approach in a paper with the delightful title _Losing Functions without Gaining Data_.#cite(<mitchellLosingFunctions2009>) For example, given the higher-order expression

```haskell
map (\x -> x + n) xs
```

we can specialize `map` for the structure of the supplied function, even if `n` is unknown:

```haskell
mapAdd n []     = []
mapAdd n (x:xs) = x + n : mapAdd n xs
```

The captured variable becomes an ordinary parameter, and the function body becomes part of the specialized program. Unlike the case of defunctionalization, we do not need to introduce a new data type.

The nice thing about this approach is that we can keep higher-order functions in our source code without necessarily requiring general higher-order machinery in the resulting program. In fact, the `group` combinator is an abstraction we would have been tempted to introduce even if we had started with an entirely imperative algorithm.

== What Happens to Higher-Order Functions?

The general task of transforming a higher-order program into a first-order one is sometimes called _firstification_.#cite(<nelanFirstification1991>) Looking back at our translation, we have encountered three rather different ways of accomplishing it. What I find interesting is that we did not have to decide in advance which transformation to apply. Instead, we tried to derive the imperative program we wanted, and whenever we got stuck, we examined what the higher-order functions were actually doing.

#table(
  columns: (1fr, 1fr),
  inset: 0.5em,
  [What do we know about the functions?], [What can we do?],
  [Their applications follow a control discipline that the target language can express.], [Recover direct style.],
  [Their construction forms and algebraic properties are known.], [Defunctionalize and refine.],
  [Their relevant code structure is statically available.], [Specialize.],
)

These are not mutually exclusive possibilities. In our treatment of `OutGroup`, for instance, recovering direct style determined how a printing computation should communicate with the rest of the program, while defunctionalization determined how it should be represented before it could be executed.

Perhaps the more interesting way to read this table is backwards. Higher-order functions allow us to make implicit control flow explicit, to represent a computation by its behaviour rather than by a concrete data structure, and to abstract over the differences between several programs. These are quite different things to accomplish using the same language mechanism. Understanding these differences helps us decide not only how to eliminate higher-order functions, but also when to introduce them in the first place.

The next time I encounter a complicated higher-order algorithm that I would like to implement in Rust, I will probably not begin by working out the lifetimes of its closures or deciding which ones should be boxed. I will first try to calculate the program I want. Whenever the calculation gets stuck, I will ask what prevents me from expressing the computation directly, and what information actually needs to be preserved between the construction of a function and its application. Sometimes the answer suggests a different organization of control flow; sometimes it suggests a data structure; and sometimes it turns out that the higher-order abstraction was perfectly fine to begin with.

Here's what I find particularly fascinating about this exercise: by trying to program without higher-order functions, we have learned a little more about what they are good for.

That's exactly why I love programming languages!

#bibliography("references.bib")
