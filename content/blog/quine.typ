#import "/templates/post.typ": post
#show: post.with(
  title: "Let's Play Quine!",
  pubDate: datetime(year: 2026, month: 8, day: 26),
)

= Let's Play Quine!

How can one write a program whose output is exactly its own source code?

Such programs are known as _quines_, a name introduced by Douglas Hofstadter in his 1979 book _Gödel, Escher, Bach_@hofstadterGodelEscherBach1979, in honor of the philosopher Willard Van Orman Quine.

The most obvious solution is to read the program's source file and print its contents. In Python, this can be written as:

```python
from pathlib import Path

print(Path(__file__).read_text(), end='')
```

Anyone familiar with quines will immediately object that reading one's own source code is cheating. A proper solution would look something like this:

```python
s = 's = {!r}\nprint(s.format(s))'
print(s.format(s))
```

There is something rather mysterious about this little program. The string it contains resembles the program itself, but is not quite a copy of it. Somehow, by formatting this string with itself, the program reconstructs the missing part.

Why does this work? And why is the first solution considered cheating while the second is not? To answer these questions, we will begin by examining what it means for a program to reproduce itself, and then derive a construction from one of the most remarkable theorems in computability theory.

== What Counts as a Quine?

One possible objection to the source-reading solution is that it depends on the availability of its source file at runtime. If a program is compiled into an executable and moved elsewhere, it may no longer have access to its original source.

This limitation, however, can easily be circumvented. Rust provides an `include_str!` macro that reads a text file at compile time and embeds its contents as a string literal. Assuming the following program is stored in a file named `main.rs`, it will print its own source:

```rust
fn main() {
    print!("{}", include_str!("main.rs"));
}
```

Once compiled, this program can reproduce its source even after the original file has been deleted. It is just as self-contained at runtime as our two-line Python quine. The distinction we are looking for must therefore lie somewhere other than the availability of the source file.

Imagine, for instance, a programming language with a primitive called `current_source()` that returns the source code of the currently executing program. In such a language, we could write:

```python
print(current_source())
```

Unlike reading a file, this operation need not involve the file system or any other external device. It might be deterministic and leave the entire machine state unchanged. Yet it has something in common with reading a file: it obtains information from the context in which the computation takes place.

A program's source code plays two distinct roles. As code, it determines the computation to be performed; as data, it is a string that the computation can manipulate. Executing a program requires the language implementation to know the former, but does not necessarily make the latter available to the program itself. A reflection primitive such as `current_source()` exposes this otherwise implicit information to the computation.

The distinction between our examples can thus be understood in terms of their interaction with the execution context. Reading a source file obtains the program's representation from the file system; invoking `current_source()` obtains it from the language runtime. The two-line Python program, by contrast, constructs its representation from a string already present as ordinary program data.

The interesting challenge is to reproduce a program's source through computation alone. For the purposes of this article, we adopt a strict convention: a quine may perform arbitrary internal computation, but its only interactions with the execution context must be those that produce its textual output.

== An Observational Semantics of Quines

To formalize this convention, we distinguish internal computation from interaction with the execution context. The context encompasses resources and information that a program can access through its environment, including the file system, environment variables, and reflective access to the enclosing program.

We call interactions with this context _effects_. An effect need not modify the context: obtaining information from it is an effect as well. Reading a file and requesting the current program's source are therefore both effects, even if neither changes the surrounding system.

We record these effects as events in our semantics. Printing a string $s$ produces an event $upright("Print")(s)$, reading a file $f$ produces an event $upright("Read")(f)$, and requesting the source of the enclosing program produces an event $upright("ReflectSelf")$. Ordinary computation on available values, such as arithmetic and string manipulation, produces no observable events. The events describe the interactions we choose to observe, rather than merely the changes made to machine state.

Let $upright("Str")$ be the set of finite strings over a fixed character alphabet, and let $upright("Src") subset.eq upright("Str")$ be the set of valid source strings of closed programs. A source string includes its whitespace, comments, and punctuation: two source strings may describe the same computation without being textually identical.

Assuming deterministic execution from a fixed initial environment with no program-specific input, we describe the behavior of a program by a partial function

$
  ⟦-⟧: upright("Src") harpoon.rt upright("Event")^*.
$

If a program $p$ terminates successfully, $⟦p⟧$ is the sequence of observable events produced during its execution, which we call its _trace_. Otherwise, $⟦p⟧$ is undefined.

For a compiled language, the execution being observed includes compilation as well as runtime. We observe the operations requested by the source program at either stage, rather than every action performed by the language implementation. Receiving the initial source string is part of starting an execution; explicitly requesting a copy of that string is an interaction with the execution context. Under this interpretation, the file read requested by Rust's `include_str!` belongs to the trace.

Let $upright("PrintEvents")$ be the set of all events of the form $upright("Print")(s)$. Given a trace, let $upright("out")$ extract the strings from its printing events and concatenate them in order, ignoring all other events.

*Definition (Quine).* A nonempty source string $p in upright("Src")$ is a _quine_ if its execution terminates successfully and

$
                  ⟦p⟧ & in upright("PrintEvents")^*, \
  upright("out")(⟦p⟧) & = p.
$

The first condition ensures that the program performs no observable operations other than printing, while the second ensures that its output reproduces its exact source. We exclude the empty string to avoid the trivial solution of an empty program producing no output.

== Quines and Fixed Points

At first sight, constructing a quine appears to involve an infinite regress. To reproduce its source, a program seems to need a copy of that source. But putting such a copy inside the program makes the program larger, so the copy must be enlarged as well. The same problem arises again, with no apparent point at which the process can stop.

Rather than trying to construct such a program immediately, let us examine the mathematical property it must satisfy. Executing a program and collecting its textual output defines a partial function $f: upright("Src") harpoon.rt upright("Str")$ given by $f(p) = upright("out")(⟦p⟧)$. A quine is a nonempty fixed point of this function whose execution produces only printing events.

Unfortunately, arbitrary computable functions need not have fixed points. The function that appends a character to its input, for example, has no fixed point on finite strings. What makes our particular function different?

Computability theory suggests approaching the problem through a different kind of fixed point. Instead of considering a function that executes a program and returns its output, consider a function that transforms one program into another.

Let $F: upright("Src") -> upright("Src")$ be a total computable program transformation. We are interested in constructing a program $q$ such that

$
  ⟦q⟧ = ⟦F(q)⟧.
$

The source strings $q$ and $F(q)$ need not be identical. They only need to have the same behavior under our observational semantics, including whether their successful execution traces are defined.

To see how this relates to quines, let $upright("emit")(x)$ construct a program that terminates successfully and prints the string $x$, without performing any other observable operation. Such a transformation can be implemented by placing an appropriately escaped string literal into an output statement.

If we choose $F(p) = upright("emit")(p)$ and obtain a behavioral fixed point $q$, then

$
  ⟦q⟧ = ⟦upright("emit")(q)⟧ = [upright("Print")(q)].
$

The program $q$ is consequently a quine, provided it is nonempty.

Our original problem has become a special case of a more general question: can we construct a program whose behavior agrees with that of a transformation applied to its own description?

This is precisely the kind of question addressed by Kleene's second recursion theorem.

== Kleene's Second Recursion Theorem

#let run = math.op("run")
#let specialize = math.op("specialize")
#let transform = math.op("transform")

In computability theory, a program is not merely something that can be executed; it is also something that can be manipulated as data. A program has a finite description, which we can encode as a natural number, pass as an argument to another program, or use to construct new programs. This dual role of programs, as both computations and data, is central to Kleene's second recursion theorem@kleeneNotationOrdinalNumbers1938
#footnote[
  In the conventional formulation, we write $(phi_e)_(e in NN)$ as an acceptable numbering of the partial computable functions.
  Here we adopt a notation that emphasizes the computational interpretation of the theorem, where
  the expression `run(p, y)` corresponds to $phi_p(y)$.
].

Let us introduce two operations on program descriptions. The first is `run`, which executes a program on a given input. We write $run (p, y)$ for the result of executing program `p` on input `y`. Since a program may fail to terminate, this operation is partial.

The second operation is `specialize`, which constructs a new program by fixing the first input of an existing program. For example, given a program that adds two numbers,

```python
def add(x, y):
    return x + y
```

specializing it to the number `3` produces a program equivalent to the following:

```python
def add_three(y):
    return add(3, y)
```

In general, specialization satisfies the following property:

$
  run (specialize (p, x), y) = run (p, x, y)
$

Computing `specialize(p, x)` does not execute `p`. It merely constructs the description of another program. Unlike `run`, specialization is a total computable operation: we can construct a specialized program even when the program being specialized never terminates.#footnote[
  This is the $m = n = 1$ instance of the _s-m-n theorem_, traditionally written as $phi_(s(p, x))(y) = phi_p(x, y)$.
  // Formally, programs are numbered by natural numbers, and multiple inputs are represented using a computable encoding of tuples. Universality and effective specialization are the essential properties of the acceptable numbering used in this proof.
]

With these two operations, we can state Kleene's theorem in a form that closely resembles a programming problem.

*Theorem (Kleene's second recursion theorem).* For every total computable program transformation `transform`, there exists a program `p` such that, for every input `y`,

$
  run (p, y) = run (transform (p), y)
$

Here and throughout the proof, equality means equality of partial computations: both sides return the same value, or neither is defined.

In other words, every computable transformation of programs has a behavioral fixed point. The programs `p` and `transform(p)` need not have identical descriptions; they only need to compute the same function.

=== Deriving the Fixed Point

How might we construct such a program?

If we already had its description `p`, implementing the desired behavior would be straightforward:

```text
def desired(y):
    return run(transform(p), y)
```

The difficulty is that `p` must be the description of `desired` itself. We seem to need the program's description before we have finished constructing the program.

Specialization offers a way to postpone part of this construction. Instead of constructing the desired program directly, let us first construct a helper program `d` with two inputs, and then specialize it to some value `x`. Our desired program will consequently be

$
  p = specialize (d, x)
$

Substituting this expression into the fixed-point equation gives

$
  & run (specialize (d, x), y) \
  & = run (transform (specialize (d, x)), y)
$

By the defining property of specialization, the left-hand side is simply `run(d, x, y)`. The helper program must therefore satisfy

$
  & run (d, x, y) \
  & = run (transform (specialize (d, x)), y)
$

for the value of `x` that we eventually choose.

We can now see what the helper needs to do. It receives `x` and `y` as inputs, constructs a specialized program, transforms that program, and executes the result. There is just one piece of information it is missing: its own description `d`.

But we have not yet decided what value to supply as `x`. Since we are free to choose this value after constructing the helper, why not use it to supply the missing information? If we intend to choose `x = d`, we can implement the helper as follows:

```python
def helper(x, y):
    p = specialize(x, x)
    r = transform(p)
    return run(r, y)
```

This is an ordinary program. It makes no reference to its own description, and every operation it performs can be implemented using the facilities we have introduced. We can therefore construct it and obtain its description, which we call `d`.

Now comes the final step: specialize the helper to its own description.

$
  p = specialize (d, d)
$

Let us check that the resulting program satisfies the desired fixed-point equation:

$
  run (p, y) & = run (specialize (d, d), y) \
             & = run (d, d, y) \
             & = run (transform (specialize (d, d)), y) \
             & = run (transform (p), y)
$

And that proves the theorem.

The operation that emerged from our construction,
// ```text
// specialize(x, x)
// ```
$specialize(x, x)$,
is called _diagonal specialization_.#footnote[
  The term _diagonal_ refers to supplying the same value to both arguments of a binary operation. The derivation presented here is a reconstruction of the mathematical motivation behind the proof, rather than an account of its historical discovery.
] Its two arguments serve different purposes: the first identifies a program to be specialized, while the second supplies a value to that program. By making these arguments identical, we arrange for a program to receive its own description as ordinary data.

The crucial step was to postpone supplying that description until after the helper had been constructed. In this way, the apparently circular problem of constructing a program that knows its own description becomes a sequence of ordinary program-construction operations.

== From Program Numbers to Source Code

The recursion theorem gives us an immediate example of self-reference. Let `transform` take a program description `n` and return a program that ignores its input and returns `n`. The theorem supplies a description `p` such that `run(p, y)` returns `p` for every input `y`. We have obtained a program that returns its own number.

A quine, however, must print its exact source rather than an abstract program number. It must also satisfy our restriction on observable effects. To obtain such a program, we will translate the construction in the proof into operations on source strings.

=== Specialization and Program Templates

The source-level counterpart of specialization is filling a slot in a program template. Consider the following piece of Python code, where the square denotes a place to insert a string literal:

```text
s = □
print(s)
```

Filling this slot with a literal representing the string `Hello` gives an ordinary closed program:

```python
s = 'Hello'
print(s)
```

Let $upright("Tpl")$ be a set of such templates, each consisting of two source strings $u$ and $v$ surrounding a single slot. We assume that filling the slot with any valid string literal produces a closed program. If $upright("lit")(c)$ constructs a source-level literal denoting the string $c$, then specialization can be expressed as

$
  upright("plug")(T, c) = u dot upright("lit")(c) dot v,
$

where $T = (u, v)$ and $dot$ denotes string concatenation.

In the numerical proof, a program number serves both as an identifier of a program and as an ordinary value that can be passed to another computation. We need a corresponding representation for templates. Since a template consists of two finite strings, we can encode it as a single string by an effective, reversible operation $upright("quote"): upright("Tpl") -> upright("Str")$.

Quotation here is simply the encoding of an explicitly supplied template. It does not involve reflective access to the currently executing program. It turns a known syntactic object into data, rather than retrieving an implicit program representation from the execution context.

We can now translate the diagonal specialization `specialize(x, x)` into our source-level setting:

$
  upright("diag")(T) = upright("plug")(T, upright("quote")(T)).
$

Given the representation $c = upright("quote")(T)$, a program can compute this specialization by decoding $c$ to recover $T$ and then inserting a literal representing $c$ into the recovered template:

```text
def diagonalize(c):
    t = decode_template(c)
    return plug(t, c)
```

Both steps are ordinary string computations. We assume that they can be implemented in the target language without producing observable events.

=== Constructing a Behavioral Fixed Point

Recall the helper program from the numerical proof:

$
  run (d, x, y) = run (transform (specialize (x, x)), y).
$

Its computation consists of three steps: construct the diagonal specialization, apply the program transformation, and execute the resulting program.

For a total computable source transformation $F: upright("Src") -> upright("Src")$, the same helper can be expressed as a source template $D_F$:

```text
c = □
q = diagonalize(c)
r = compute_F(q)
run(r)
```

Here, `compute_F` implements the transformation $F$, while `run` executes the program represented by its argument. The additional input $y$ is absent because we are considering closed programs.

Suppose that `compute_F` can be implemented without observable effects, and that `run` faithfully reproduces the successful execution behavior of its argument without introducing additional observable events. All necessary helper implementations must be included in the template or supplied by the fixed runtime.

Filling the slot with the representation of a template $T$ then gives a program whose behavior satisfies

$
  ⟦upright("plug")(D_F, upright("quote")(T))⟧ = ⟦F(upright("diag")(T))⟧.
$

The final step of the numerical proof was to specialize the helper to its own number. We perform exactly the same operation here, setting $q = upright("diag")(D_F)$. Consequently,

$
  ⟦q⟧ & = ⟦upright("plug")(D_F, upright("quote")(D_F))⟧ \
      & = ⟦F(upright("diag")(D_F))⟧ \
      & = ⟦F(q)⟧.
$

Under the stated assumptions, we have obtained a source-level behavioral fixed point.

This is the same construction as in Kleene's proof, with source templates replacing program numbers and successful execution traces replacing partial numerical functions. Preserving the full trace, rather than merely the final output, allows us to reason about the additional effect restriction in our definition of a quine.

== Constructing a Quine

We can now return to our original choice of program transformation, $F(p) = upright("emit")(p)$, where $upright("emit")(p)$ constructs a program that prints $p$.

For this particular transformation, the helper takes the following form:

```text
c = □
q = diagonalize(c)
r = emit(q)
run(r)
```

The last two operations construct a program that prints $q$ and then execute that program. Their combined behavior is simply to print $q$. We can therefore replace them with a direct output operation, obtaining a much simpler helper template:

```text
c = □
q = diagonalize(c)
write_exactly(q)
```

Notice that we make this simplification before specializing the template to its own description. The program must reconstruct the source of the template from which it is actually constructed.

Let $D$ denote this simplified template, and let $q = upright("diag")(D)$. During execution, the variable `c` contains $upright("quote")(D)$, so `diagonalize(c)` computes precisely $upright("diag")(D)$, which is $q$ itself. The final statement prints the result.

Since diagonalization is an internal computation and the final statement produces only textual output, we have

$
  ⟦q⟧ = [upright("Print")(q)].
$

Thus $q$ satisfies our definition of a quine.

The general construction used a facility for executing arbitrary generated programs, but the quine construction requires no such facility. All we need is the ability to represent templates, specialize them, and print the resulting strings.

What began as a problem about self-reproduction has become a concrete programming task: implement diagonal specialization on source templates.

== From the Proof to Python

Let us finally return to the two-line Python quine:

```python
s = 's = {!r}\nprint(s.format(s))'
print(s.format(s))
```

Our construction tells us that we need a template which receives its own representation, computes its diagonal specialization, and prints the result. In Python, string formatting provides a particularly convenient way to implement this operation.

Consider the template $D$ given by

```text
s = □
print(s.format(s))
```

We represent this template by a string $t$ in which the slot is replaced with Python's formatting field `{!r}`:

```text
s = {!r}
print(s.format(s))
```

The `!r` conversion inserts the `repr` representation of a value. For the string used here, `repr` produces a valid Python string literal, complete with quotation marks and escaped newline characters. It thus implements the literal-construction operation needed by specialization.

We adopt the convention that the template representation $t$ omits the final newline, while the complete source string ends with exactly one newline. If $N$ denotes that newline character, plugging a string $c$ into our template amounts to computing

$
  upright("plug")(D, c) = t."format"(c) dot N.
$

Since $t$ is itself the representation of $D$, the diagonal specialization of $D$ is

$
  q & = upright("plug")(D, upright("quote")(D)) \
    & = t."format"(t) dot N.
$

Writing out the resulting source gives our original program:

```python
s = 's = {!r}\nprint(s.format(s))'
print(s.format(s))
```

When this program runs, the assignment restores the template representation $t$. The call `s.format(s)` fills the template's replacement field with a string literal representing that same template. Finally, `print` appends the newline required by our convention. Its output is exactly $t."format"(t) dot N = q$.

The two occurrences of `s` in `s.format(s)` correspond to the two occurrences of `d` in `specialize(d, d)` from Kleene's proof. One supplies the program to be specialized; the other supplies its description as data.

We began with the apparent impossibility of fitting a complete copy of a program inside itself. The recursion theorem resolves this difficulty by constructing a helper that receives its own description through specialization. Once given that description, the helper can reconstruct the complete program.

A quine is simply a program that has decided to print the result.

// == Further Reading

// For another account of the relationship between the recursion theorem and program construction, see _Kleene Second Recursion Theorem: A Functional Pearl_@kleeneSecondRecursionTheoremPearl, which explores the theorem from the perspective of staged programming.

#bibliography("references.bib")
