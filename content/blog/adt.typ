#import "/templates/post.typ": post
#import "/components/web.typ": *
#show: post.with(
  title: "Recursive Algebraic Data Types are Interesting",
  pubDate: datetime(year: 2026, month: 9, day: 30),
  draft: true,
)

#let cong = math.class("relation", "≅")
#let List = math.mono("List")
#let Tree = math.mono("Tree")
#let colim = math.op("colim", limits: true)
#let lim = math.op("lim", limits: true)
#let prod = math.op("∏", limits: true)
#let PSh = math.sans("PSh")
#let Sh = math.sans("Sh")

= Recursive Algebraic Data Types are Interesting

#aside(is-note: true)[_Note_: This article originated from some supplementary materials I prepared while serving as a teaching assistant for Introduction to Computing (Honor Class on Functional Programming). As the discussion gradually wandered beyond the scope of the course, I decided to turn it into an independent article.]

One of my favorite things about algebraic data types#footnote[
  *Algebraic data types.* For an introduction to the algebraic interpretation of types, see #link("../parametricity/#loc-4")[my previous article on parametricity]. Throughout the article, addition of types denotes a tagged, disjoint union, and multiplication denotes a Cartesian product.
] is how seriously we can take the word _algebraic_. We are accustomed to interpreting a type with two alternative constructors as a sum, and a constructor with multiple arguments as a product. But if these operations really deserve their algebraic names, perhaps there is something more we can do with them. Instead of merely translating type declarations into algebraic expressions, can we actually solve equations involving types?

== A Taste of Recursive Algebraic Data Types

The algebra of types allows us to build complicated types out of simple ones through addition, multiplication, and exponentiation. There is, however, a limitation to these operations: starting with finite types and applying a finite number of such operations, we can only obtain another finite type. Recursive data types offer a surprisingly economical way around this limitation. Consider the familiar declaration of a list in Haskell:

```haskell
data List a = Nil | Cons a (List a)
```

A list is either empty or consists of an element followed by another list. The two alternatives correspond to a sum, while the two arguments of `Cons` correspond to a product. Writing $A$ for the element type and $L$ for the list type, we obtain the equation

$
  L cong 1 + A times L,
$

where $cong$ denotes a type isomorphism. The constructor `Nil` accounts for the singleton type $1$, and `Cons` accounts for the product $A times L$.

There is something curious about this equation. We ordinarily think of a list as a sequence of elements, possibly of considerable length, yet its algebraic description makes no mention of sequences or lengths. It merely describes a choice between two constructors, one of which refers back to the type itself. Can we recover our familiar understanding of lists from this rather modest equation?

Let us temporarily regard the type equation as an ordinary algebraic equation in a variable $z$:

$
  L = 1 + z L.
$

Solving for $L$ gives

$
  L = frac(1, 1 - z).
$

Division is not among our operations on types, but the expression on the right has a familiar expansion. Interpreting it as a _formal power series_#footnote[
  *Formal power series.* A formal power series $sum_(n >= 0) c_n z^n$ is a sequence of coefficients equipped with addition and multiplication. Addition is coefficientwise, while the coefficient of $z^n$ in a product is the finite sum $sum_(i = 0)^n c_i d_(n - i)$. These operations make $R [[z]]$ a ring whenever $R$ is a commutative ring. The identity $(1 - z) (1 + z + z^2 + dots.c) = 1$ holds in this ring without any assumption concerning numerical convergence. Herbert S. Wilf's _generatingfunctionology_ provides an accessible introduction to these techniques.
]#cite(<wilfGeneratingfunctionology1994>), we obtain

$
  L = 1 + z + z^2 + z^3 + dots.c.
$

Unlike the fraction from which it was derived, this expression involves only sums and products, precisely the operations that we already understand in the algebra of types. More importantly, it no longer refers to $L$ itself. Replacing the formal variable $z$ with the element type $A$ suggests the following representation:

$
  bbox(List (A) cong 1 + A + A^2 + A^3 + dots.c)
$

The interpretation is quite natural. The first summand represents the empty list, the second represents lists with one element, and $A^n$ represents ordered tuples of $n$ elements. The infinite sum collects all possible finite lengths into a single type. Indeed, given a finite list, we can read its elements into a tuple and place that tuple in the summand corresponding to its length. Conversely, given an element of the $n$-th summand, we can construct a list by applying `Cons` to its $n$ elements and ending with `Nil`. These two operations are inverse to each other.

What I find particularly pleasing about this calculation is that the algebra has recovered a description of lists that was not explicit in their original declaration. We started with a recursive description, in which a list was defined in terms of another list, and arrived at a description that classifies lists by their lengths. The exponent of each term tells us how many times the recursive constructor has been applied.

This suggests that solving a recursive type equation might reveal something about the internal structure of its values. For lists, the answer happens to be rather obvious. Let us try something less obvious.

== Binary Trees and Catalan Numbers

Consider a binary tree whose non-empty nodes each carry an element of type $A$:

```haskell
data Tree a
  = Empty
  | Node a (Tree a) (Tree a)
```

Unlike a list, a binary tree has two recursive components. Its type equation is therefore

$
  T cong 1 + A times T^2.
$

Applying the same algebraic trick as before, we consider the formal equation

$
  T = 1 + z T^2.
$

What should we expect from a power series solution to this equation? A tree with $n$ non-empty nodes contains $n$ elements of type $A$, so we might hope that the term $z^n$ corresponds to $A^n$. There is, however, a new ingredient: whereas a list of a given length has only one possible shape, a binary tree with a given number of nodes can have many different shapes. Two nodes, for instance, can form either a root with a left child or a root with a right child.

Consequently, a power series of the form

$
  T = sum_(n = 0)^infinity c_n z^n
$

should tell us not only how many elements a tree contains, but also how many ways those elements can be arranged into a tree. The coefficient $c_n$ would count the possible shapes of a binary tree with $n$ non-empty nodes.

To see why this interpretation works, let $S_n$ be the set of ordered binary-tree shapes with exactly $n$ non-empty nodes. Every finite binary tree can be separated into its shape and its node labels: erase the labels to obtain an element of $S_n$, and record the labels in preorder to obtain an element of $A^n$. Conversely, the shape determines where each of those labels belongs. We therefore have the type isomorphism

$
  Tree (A) cong sum_(n = 0)^infinity S_n times A^n.
$

The shape of a non-empty tree consists of a root together with two smaller tree shapes. If the left subtree contains $i$ nodes, the right subtree must contain $n - 1 - i$ nodes. Hence, writing $c_n = | S_n |$, we obtain

$
  c_0 = 1, wide c_n = sum_(i = 0)^(n - 1) c_i c_(n - 1 - i).
$

But this is exactly the recurrence obtained by comparing the coefficients of $T = 1 + z T^2$. The algebraic equation for the type and the generating-function equation for its shapes agree because they describe the very same recursive decomposition.#footnote[
  *The symbolic method.* The systematic translation of combinatorial specifications into generating-function equations is known as the symbolic method. See Chapter I of Flajolet and Sedgewick's _Analytic Combinatorics_. Its treatment of combinatorial constructions has much in common with the familiar algebra of data types.
]#cite(<flajoletAnalyticCombinatorics2009>)

We could now solve the quadratic equation and expand the resulting square root. There is, however, a more systematic technique for extracting the coefficients of a recursively defined power series: the _Lagrange inversion formula_.#footnote[
  *Lagrange inversion.* The formula used here holds for $n >= 1$ over a field of characteristic zero, with $phi (0) != 0$. The equation $U = z phi (U)$ determines a unique formal power series $U$ with zero constant term. See Wilf, _generatingfunctionology_, §5.1, for a derivation and further applications.
]#cite(<wilfGeneratingfunctionology1994>) In the form that we need, if $U (z) = z phi (U (z))$, where $U$ has zero constant term, then

$
  [z^n] U (z) = frac(1, n) [t^(n - 1)] phi (t)^n.
$

Here $[z^n] U (z)$ denotes the coefficient of $z^n$ in $U (z)$.

Setting $U = T - 1$ transforms our equation into $U = z (1 + U)^2$, to which we can directly apply the formula:

$
  [z^n] U (z) &= frac(1, n) [t^(n - 1)] (1 + t)^(2 n) \
  &= frac(1, n) binom(2 n, n - 1) \
  &= frac(1, n + 1) binom(2 n, n).
$

Adding back the constant term, we arrive at

$
  T &= sum_(n = 0)^infinity frac(1, n + 1) binom(2 n, n) z^n \
  &= 1 + z + 2 z^2 + 5 z^3 + 14 z^4 + dots.c.
$

The numbers that have appeared in our calculation are the famous _Catalan numbers_:

$
  C_n = frac(1, n + 1) binom(2 n, n).
$

#let tree-shape-description = "Five rooted binary trees: a left-left chain, a left-right chain, a root with two children, a right-left chain, and a right-right chain."

#figure(
  web(invert(render(box(width: 15em, height: 2.6em, {
    let trees = (
      ((-1, 1, 0), (-2, 2, 1)),
      ((-1, 1, 0), (0, 2, 1)),
      ((-1, 1, 0), (1, 1, 0)),
      ((1, 1, 0), (0, 2, 1)),
      ((1, 1, 0), (2, 2, 1)),
    )
    for (index, children) in trees.enumerate() {
      let origin = (3 * index + 1.5) * 1em
      let nodes = ((origin, 0.3em),) + children.map(((x, depth, _)) => (
        origin + x * 0.52em,
        0.3em + depth * 0.95em,
      ))
      for (child, (_, _, parent)) in children.enumerate(start: 1) {
        place(top + left, line(start: nodes.at(parent), end: nodes.at(child), stroke: 0.075em))
      }
      for (x, y) in nodes {
        place(top + left, dx: x - 0.15em, dy: y - 0.15em, circle(radius: 0.15em, fill: black))
      }
    }
  }))), render: body => html.span(role: "img", aria-label: tree-shape-description, body)),
  caption: [The five ordered binary-tree shapes with three non-empty nodes, corresponding to the term $5 A^3$. Empty children are omitted.],
  alt: tree-shape-description,
)

Returning to our algebra of types, we can now write

$
  bbox(Tree (A) cong 1 + A + 2 A^2 + 5 A^3 + 14 A^4 + dots.c)
$

where $n B$ denotes the sum of $n$ copies of the type $B$.

Notice how much information has been extracted from a single line of Haskell. There was no explicit enumeration of tree shapes in the declaration of `Tree`, nor was there any mention of binomial coefficients. Yet the declaration contains enough structural information to determine them. Addition records alternatives, multiplication records independent choices of components, and recursion allows these choices to be repeated at arbitrarily large scales. The generating function translates this structural information into something we can manipulate using ordinary algebra.

In this sense, an algebraic data type is also a combinatorial specification. The same expression can describe a datatype to a programmer and a counting problem to a combinatorialist.

== Formal Parameters and Completion

When we began our discussion of recursive types, we chose lists as our first example. One might wonder why we did not start with an even simpler recursive type: the natural numbers.

```haskell
data Nat = Zero | Succ Nat
```

Reading this declaration algebraically gives us $N cong 1 + N$. Following our previous approach, we might try to solve the corresponding equation

$
  N = 1 + N.
$

Unfortunately, subtracting $N$ from both sides leaves us with $0 = 1$. Our algebraic trick, which worked so beautifully for lists and binary trees, seems to fail for the simplest recursive data type of all.

What distinguishes the natural numbers from our previous examples? In both lists and binary trees, every application of a recursive constructor introduces an element of type $A$. The corresponding formal variable $z$ therefore remembers something about the construction of a value: its exponent records how many elements have been introduced. Natural numbers carry no such elements, but they possess an equally natural notion of size—the number of times `Succ` has been applied. Let us introduce a formal variable to record this quantity, giving each application of `Succ` a weight of $z$. The resulting equation is

$
  N = 1 + z N,
$

and its solution is once again the geometric series $N = 1 + z + z^2 + dots.c$. Each coefficient is $1$, telling us that there is exactly one natural number constructed with any given number of successors. Translating this information back into the algebra of types, we obtain

$
  NN cong underbrace(1 + 1 + 1 + dots.c, "countably many summands").
$

The natural numbers are, after all, the type of lists whose elements carry no information. Each list is distinguished solely by its length.

This example reveals the role of the formal variable in our calculations. It is a marker of size, allowing us to separate recursive structures into collections of finite objects. Mathematicians call such an organization a _grading_.#footnote[
  *Grading.* More generally, a graded set consists of a family of sets $(S_n)_(n in NN)$, where $S_n$ contains the objects of size $n$. When each $S_n$ is finite, its ordinary generating function is $sum_n | S_n | z^n$. Disjoint union adds these generating functions, while Cartesian product, equipped with the sum of the sizes of its components, multiplies them. The formal variable records size rather than the identity of a particular element type.
] A formal power series lets us work with arbitrarily large structures while keeping the information associated with each individual size separate. The original equation $N = 1 + N$ forgets precisely this information, whereas the graded equation $N = 1 + z N$ retains it.

There is, however, a more fundamental difficulty with the expression we have obtained. We began with an algebra of types that provides addition and multiplication, and our calculations have led us to expressions involving infinitely many summands. The natural number type requires a countably infinite sum of singleton types; the list type requires a countably infinite sum of finite products. Such expressions extend beyond the operations with which we started.

This situation has a familiar counterpart elsewhere in mathematics. Rational numbers support the ordinary operations of arithmetic, yet there are natural mathematical constructions, such as taking the limit of a Cauchy sequence, whose results need not be rational. By passing from the rationals to the reals, we obtain a richer system in which those constructions become possible while preserving the arithmetic we already had.

We would like to do something similar for the algebra of types: enlarge our collection of types so that the infinite expressions arising from recursive definitions become meaningful, while preserving the existing operations and their relationships. In other words, we would like a _completion_ of our type algebra.

== A Categorical Completion of the Type Algebra

The algebra of types has a natural categorical formulation. A category with finite products, finite coproducts, and exponentials is called a _bicartesian closed category_ (BiCCC). Its objects represent types, and its morphisms represent functions. The familiar operations of the type algebra then acquire categorical interpretations:#footnote[
  *Bicartesian closed categories.* The categorical interpretation of function types is expressed by the natural isomorphism \
  $cal(C) (X times A, B) cong cal(C) (X, B^A).$ \
  In particular, $A times -$ is a left adjoint and therefore preserves coproducts. This accounts for the familiar distributive law $A times (B + C) cong A times B + A times C$. The recursive type expressions considered in this article are polynomial in their recursive variables.
]

#table(
  columns: (1fr, 1fr),
  inset: 0.5em,
  table.header([*Type expression*], [*Categorical interpretation*]),
  [$0$], [Initial object],
  [$1$], [Terminal object],
  [$A + B$], [Coproduct],
  [$A times B$], [Product],
  [$B^A$], [Exponential object],
)

The category of finite sets is an example of a BiCCC. We can form the sum of two finite sets, the product of two finite sets, and the set of all functions between them. Nevertheless, there is no finite set corresponding to $1 + 1 + 1 + dots.c$. Thus, even a category that fully supports the ordinary algebra of types need not contain the objects suggested by our recursive type equations.

Suppose we have a small BiCCC $cal(C)$, and we wish to embed it into a larger category that admits arbitrary small limits and colimits. A natural candidate is its category of _presheaves_,

$
  PSh (cal(C)) = [cal(C)^(upright("op")), bold("Set")].
$

A presheaf associates a set of values with each object $X$ of $cal(C)$, together with a way of transporting those values along morphisms into $X$. We can interpret a type $A$ as such a presheaf by considering not merely its individual inhabitants, but all its parameterized inhabitants: functions $X -> A$, for every possible parameter type $X$. This gives the celebrated _Yoneda embedding_:#footnote[
  *The Yoneda embedding.* The Yoneda lemma gives a natural bijection \
  $op("Nat") (y (A), H) cong H (A)$ \
  for every presheaf $H$. Taking $H = y (B)$ shows that functions between the original types correspond exactly to natural transformations between their representable presheaves.
]

$
  y : cal(C) arrow.r.long PSh (cal(C)), wide y (A) = cal(C) (-, A).
$

The presheaf category provides the infinite constructions we are looking for, and the Yoneda embedding preserves the relationships between the original objects of $cal(C)$. It also preserves products and exponentials. At first sight, it seems that we have found exactly the completion we wanted.

There is one rather interesting obstacle: the Yoneda embedding does not generally preserve sums.

To understand why, let us examine the two sides of the desired isomorphism $y (A + B) cong y (A) + y (B)$ at a parameter type $X$:

$
  y (A + B) (X) &= cal(C) (X, A + B), \
  (y (A) + y (B)) (X) &= cal(C) (X, A) + cal(C) (X, B).
$

The difference is subtle but important. A function $X -> A + B$ can choose a different summand for each of its inputs. A value of the second expression, on the other hand, is either a function $X -> A$ or a function $X -> B$: the choice of summand is made once for the entire parameter type.

For example, consider the function

```haskell
choose :: Bool -> Either () ()
choose False = Left ()
choose True  = Right ()
```

This is a perfectly ordinary function into a sum type, but it cannot be regarded as a choice between a function into the left summand and a function into the right summand. It uses both summands, depending on its input.

The difficulty suggests its own solution. Although `choose` does not make a uniform choice over its entire domain, it does make a uniform choice on each of two smaller pieces: the singleton containing `False`, and the singleton containing `True`. If we can decompose the parameter type into such pieces, we can represent the function locally and then recover the original function by gluing its local descriptions together.

This property of sum types is captured by the categorical notion of _extensivity_.#footnote[
  *Extensivity.* The formal definition of an extensive category with finite coproducts requires the canonical functor \
  $(cal(C) slash A) times (cal(C) slash B) arrow.r.long cal(C) slash (A + B)$ \
  to be an equivalence, including the corresponding condition for the empty coproduct. See Carboni, Lack, and Walters for the formal definition.
]#cite(<carboniExtensiveDistributiveCategories1993>) In an extensive category, a morphism $f : X -> A + B$ induces a decomposition of its domain into two pieces,

$
  X cong X_A + X_B,
$

such that the restriction of $f$ to $X_A$ maps into $A$, and its restriction to $X_B$ maps into $B$. In the category of sets, these pieces are simply the inverse images of the two summands. Extensivity allows us to retain this familiar interpretation of sum types in an abstract category.

Assume, then, that our original category $cal(C)$ is also extensive. We regard each finite coproduct decomposition of an object as a _cover_ of that object. These covers define a Grothendieck topology $J$ on $cal(C)$. A presheaf satisfying the corresponding gluing property is called a _sheaf_: its values on an object can be recovered uniquely from their restrictions to the pieces of a covering decomposition. The process of freely equipping a presheaf with this property is called _sheafification_.#footnote[
  *Sheafification.* On the extensive category $cal(C)$, the finite coproduct decompositions form a basis for a Grothendieck topology: decompositions are stable under pullback and can be refined by further decompositions. The sheaves for this topology are precisely the presheaves that send finite coproducts to products, including the empty coproduct. See Section 7.10 of the Stacks Project for the general construction of sheafification.
]#cite(<stacksProjectSheafification>)

Our completion now takes the form

$
  bbox(cal(C) ->^(y) PSh (cal(C)) ->^(a) Sh (cal(C), J))
$

where $a$ denotes sheafification. Let us write $cal(E) = Sh (cal(C), J)$ for the resulting category and $I = a compose y$ for the embedding.

Why does this construction work? A representable presheaf $y (B)$ is already a sheaf, because functions defined on the pieces of a coproduct determine a unique function on the entire coproduct. Consequently, the original types retain their identities as representable sheaves, and the embedding remains fully faithful. Products and exponentials are also preserved.#footnote[
  *Preservation of exponentials.* The Yoneda embedding preserves products. Moreover, the exponential of two representable presheaves is again representable, since \
  $(y (B)^(y (A))) (X) &cong op("Nat") (y (X) times y (A), y (B)) \
    &cong cal(C) (X times A, B) \
    &cong cal(C) (X, B^A).$ \
  Representable presheaves are sheaves for our topology, so this exponential also has the required universal property in the sheaf category.
]

The preservation of sums can now be understood directly from the sheaf condition. Given any sheaf $H$, a finite coproduct decomposition of $A + B$ gives us $H (A + B) cong H (A) times H (B)$. By the Yoneda lemma, this means that

$
  cal(E) (I (A + B), H) &cong H (A + B) \
  &cong H (A) times H (B) \
  &cong cal(E) (I (A), H) times cal(E) (I (B), H).
$

This is precisely the universal property of a coproduct. Hence $I (A + B) cong I (A) + I (B)$, as desired. The empty coproduct decomposition gives the corresponding result for the empty type.

What makes this construction appealing is that the technical correction to the Yoneda embedding reflects a very concrete property of ordinary programs: a function returning a sum type may select its constructor differently for different inputs. Sheafification restores this freedom by allowing choices to be made locally and then assembled into a global description.

The resulting category $cal(E)$ is again bicartesian closed, and it admits all small limits and colimits. We have enlarged the algebra of types without changing the meaning of its original operations. Expressions such as $1 + 1 + 1 + dots.c$ and $1 + A + A^2 + dots.c$ now describe actual objects in the completed category.

In fact, if we begin with the category of finite sets, this construction recovers the category of all sets.#footnote[
  *Completing finite sets.* Take $cal(C)$ to be a small skeleton of $bold("FinSet")$. Every finite set is a finite coproduct of singletons, so a sheaf $H$ is determined by the set $H (1)$. In particular, $H (n) cong H (1)^n$, with restriction maps given by precomposition. Thus the completion is equivalent to $bold("Set")$.
] Thus, our most familiar model of types can itself be understood as the result of completing a finite algebra of types.

== Finite Construction and Initial Algebras

Now that infinite sums are available, let us return to the recursive definition of a list. We have obtained the expression

$
  List (A) cong sum_(n = 0)^infinity A^n.
$

There is a particularly natural way to arrive at this infinite sum directly from the recursive definition, without using the machinery of formal power series. Suppose we begin with no lists at all. Applying the constructors once allows us to obtain the empty list, but nothing else. Applying them again allows us to prepend an element to the empty list, obtaining lists of length one. Repeating this process gives us lists of successively greater lengths. Each stage contains all the values constructed at earlier stages, together with those that have just become possible.

Writing $F (X) = 1 + A times X$, this process is described by the chain

$
  0 & arrow.r.long F (0) \
  & arrow.r.long F^2 (0) \
  & arrow.r.long F^3 (0) \
  & arrow.r.long dots.c,
$

or, expanding its terms,

$
  0 arrow.r.long 1 arrow.r.long 1 + A arrow.r.long 1 + A + A^2 arrow.r.long dots.c.
$

The maps in this chain preserve the values that have already been constructed. Formally, the first map is the unique map $0 -> F (0)$, and each subsequent map is obtained by applying $F$ to the preceding one. This is possible because $F$ describes not only an operation on types but also an operation on functions: given $h : X -> Y$, it acts as the identity on the empty branch and applies $h$ to the recursive component of the non-empty branch. Such an operation is called a _functor_.

Let $D_n = F^n (0)$. Expanding the recursive expression shows that

$
  D_n cong sum_(k < n) A^k.
$

Every finite list appears at some stage, and each list appears unchanged at all subsequent stages. Collecting these stages while identifying their shared values gives us the infinite sum we were looking for:

$
  M = colim_n F^n (0) cong sum_(n = 0)^infinity A^n.
$

This construction is called a _colimit_. Its significance extends beyond assembling an infinite collection of values. A function out of a colimit is determined by functions out of its individual stages, provided those functions agree on everything shared between the stages. In our example, a function on all finite lists is determined by compatible functions on lists of bounded lengths.

This observation gives us a categorical explanation of one of the most familiar techniques in functional programming: structural recursion. Consider the function `foldList`:

```haskell
foldList :: b -> (a -> b -> b) -> List a -> b
foldList z step Nil = z
foldList z step (Cons x xs) =
  step x (foldList z step xs)
```

To define a function on finite lists, we provide an interpretation of the empty constructor and a way to interpret the non-empty constructor, assuming that its tail has already been interpreted. These two pieces of information are exactly what is needed to define a function $b : F (B) -> B$.

More generally, an object $B$ equipped with a morphism $b : F (B) -> B$ is called an $F$_-algebra_. The constructor function $alpha : F (M) -> M$ equips our list type with such an algebra. A function $h : M -> B$ respects the algebraic structures when

$
  h compose alpha = b compose F (h).
$

The equation says that constructing a list and then interpreting it gives the same result as interpreting its recursive component first and subsequently applying the corresponding operation of the target algebra. In programming terms, this is precisely the defining equation of a fold.

Why does every algebra $b : F (B) -> B$ determine a unique such function? We can interpret the construction stages one at a time. At stage zero, there is nothing to interpret, so we take the unique function $h_0 : 0 -> B$. At the next stage, we interpret the recursive components using the previous function and then apply $b$, giving $h_(n + 1) = b compose F (h_n)$. These functions agree on all the values shared between stages. The universal property of the colimit therefore assembles them into a unique function $h : M -> B$, whose behavior on every finite constructor expression is completely determined.

An $F$-algebra possessing this universal property is called an _initial algebra_, denoted by $mu F$. For the polynomial functors we have been considering, it can be constructed through the initial chain:#footnote[
  *The initial-chain construction.* The formula $mu F cong colim_n F^n (0)$ holds when $F$ preserves the colimit of its initial chain. Finite polynomial functors in our completed category preserve such colimits: products with fixed objects preserve colimits by Cartesian closure, and finite products of varying objects preserve filtered colimits. For binary trees, the construction stages bound tree height rather than node count. Every finite tree nevertheless appears at some finite stage.
]

$
  bbox(mu F cong colim_n F^n (0))
$

This explains something that our earlier algebraic calculations left open. A recursive type equation specifies how an object can be decomposed into its constructors, but such a decomposition does not necessarily determine the object uniquely. For instance, both the natural numbers and the natural numbers with an additional element $infinity$ admit a decomposition of the form $X cong 1 + X$, provided that successor maps $infinity$ back to itself in the latter case. Only the ordinary natural numbers, however, support the universal principle of structural recursion described above. The additional element would have to be interpreted in the ordinary natural-number algebra by some $h (infinity)$ satisfying $h (infinity) = 1 + h (infinity)$, which is impossible.

Initiality therefore tells us what it means for a type to consist precisely of the values generated by its constructors. The list type and the binary-tree type arise from this principle, as do the natural numbers. The formal power series describe their finite combinatorial structures; the initial algebra explains the computational significance of those structures.

== Keeping the Remainder

Our discussion began with the geometric series

$
  frac(1, 1 - z) = 1 + z + z^2 + dots.c.
$

There is a small detail in this familiar identity that we have so far overlooked. In elementary mathematics, we usually establish it by examining a finite sum together with its remainder:

$
  frac(1, 1 - z) = 1 + z + dots.c + z^(n - 1) + frac(z^n, 1 - z).
$

When $z$ is a real number satisfying $| z | < 1$, the remainder tends to zero as $n$ tends to infinity. The infinite geometric series is obtained by letting this remainder disappear. In formal power series, a similar phenomenon occurs: the remainder eventually has no effect on any fixed finite collection of coefficients.

What, then, does the remainder represent in the algebra of types?

Let us unfold our list equation twice:

$
  L &cong 1 + A times L \
  &cong 1 + A times (1 + A times L) \
  &cong 1 + A + A^2 times L.
$

The three summands describe three possible outcomes of examining the first two constructors of a list. Either the list is empty, or it contains one element and then ends, or it contains two elements followed by a tail that we have not yet examined. The last summand, $A^2 times L$, is exactly the type-theoretic counterpart of the remainder of the geometric series.

More generally, after $n$ unfoldings, we obtain

$
  bbox(L cong underbrace(sum_(k < n) A^k, "completed lists") + underbrace(A^n times L, "unexamined remainder"))
$

For any particular finite list, sufficiently many unfoldings will eventually reveal its end. Yet there is no uniform finite number of unfoldings after which the remainder disappears for all lists: however far we unfold the equation, there may always be a longer list. Unlike the numerical remainder of a convergent geometric series, a remainder in the algebra of types has no reason to become small in terms of its number of inhabitants.

More interestingly, Haskell allows us to define lists for which the remainder never disappears.#footnote[
  *Infinite lists in Haskell.* Lazy evaluation allows finite observations of an infinite list to be computed without evaluating its entire structure. The set-theoretic lists discussed here have defined elements and observable constructors; partial Haskell values are usually studied using domain-theoretic models.
]

```haskell
countFrom :: Integer -> List Integer
countFrom n = Cons n (countFrom (n + 1))
```

Starting from $7$, this definition produces the sequence $7, 8, 9, dots$. No finite number of unfoldings reveals a `Nil`. Nevertheless, each individual unfolding provides meaningful information: the first reveals $7$, the second reveals $8$, and so on. The program describes a list whose construction can never be completed in finitely many steps, but whose elements can be obtained one at a time.

The remainder has acquired a new significance. Instead of being something we wish to eliminate, it describes the portion of a recursive object about which we have not yet obtained information. For an infinite list, this portion persists at every finite stage. The completed summands of the geometric series, which were sufficient to describe all finite lists, can no longer account for all the values of our recursive type.

Perhaps we can understand such values by keeping track of their successive remainders rather than attempting to eliminate them.

== A Limit of Finite Observations

Formal power series already offer us an example of how an infinite mathematical object can be understood through finite information. Consider the series $1 + 2 z + 3 z^2 + dots.c$. We can examine its coefficients through successive truncations:

$
  1, wide 1 + 2 z, wide 1 + 2 z + 3 z^2, wide dots
$

Each truncation tells us a little more about the series. Given a more detailed truncation, we can recover every less detailed one simply by discarding coefficients. Conversely, a collection of truncations that agree with one another specifies a unique formal power series: each coefficient is eventually revealed and remains unchanged thereafter.

For lists, we can adopt a similar approach. Rather than asking which lists can be constructed within a given number of constructor applications, let us ask what can be learned about a list by examining a given number of constructors.

Consider the finite list $[7, 9]$. Before examining anything, we know nothing about its contents. After examining its first constructor, we know that its first element is $7$, but its tail remains unknown. The second observation reveals $9$, and the third confirms that the list ends there. Compare this with the observations of the infinite sequence $7, 9, 11, dots$:

#table(
  columns: (auto, 1fr, 1fr),
  inset: 0.5em,
  table.header([*Depth*], [*Finite list*], [*Infinite list*]),
  [0], [$[thin ?]$], [$[thin ?]$],
  [1], [$[7, thin ?]$], [$[7, thin ?]$],
  [2], [$[7, 9, thin ?]$], [$[7, 9, thin ?]$],
  [3], [$[7, 9]$], [$[7, 9, 11, thin ?]$],
  [4], [$[7, 9]$], [$[7, 9, 11, 13, thin ?]$],
  [$dots.v$], [$dots.v$], [$dots.v$],
)

Here the question mark denotes an unexamined tail. Notice that the observation $[7, 9, thin ?]$ is different from the complete list $[7, 9]$. The former tells us that the list contains at least two elements, whereas the latter additionally tells us that there are no more elements. Knowing a prefix and knowing that it constitutes the entire list are different pieces of information.

We can obtain the type of these observations directly from our finite unfolding of the list functor:

$
  F^n (X) cong sum_(k < n) A^k + A^n times X.
$

The first summands describe lists that have already been observed to end. The final summand describes the case in which we have obtained $n$ elements but have yet to examine the remaining tail. To represent this lack of information, we replace the unknown tail with the singleton type $1$. Its sole inhabitant serves as a marker for an unexamined tail. Thus, the type of observations of depth $n$ is

$
  Q_n = F^n (1) cong sum_(k < n) A^k + A^n.
$

There is a remarkable similarity between this expression and the construction stages from which we obtained the initial algebra. In fact, $Q_n cong D_(n + 1)$. Both are described by the very same sum of powers of $A$, yet they have different interpretations. In $D_(n + 1)$, the last summand represents complete lists of length $n$; in $Q_n$, it represents observations of lists that contain at least $n$ elements.

The distinction becomes especially apparent when we examine the maps connecting successive stages. During finite construction, we move from a smaller collection of values to a larger one, preserving everything that has already been constructed. During observation, we move in the opposite direction: a more detailed observation can be turned into a less detailed one by forgetting the information obtained in the last step.

We therefore obtain two chains with essentially the same objects but opposite directions of information flow:

$
  "Construction:" & 1 & arrow.r.long & 1 + A & arrow.r.long & 1 + A + A^2 & arrow.r.long & dots.c \
  "Observation:" & 1 & arrow.l.long & 1 + A & arrow.l.long & 1 + A + A^2 & arrow.l.long & dots.c
$

What differs between these chains is not simply the amount of information present at each stage, but the meaning of moving from one stage to another.

A sequence of observations represents a single list only when its members agree. For instance, an observation revealing a first element of $7$ cannot be followed by a more detailed observation whose first element is $9$. Writing $q_n : Q_(n + 1) -> Q_n$ for the map that forgets the last observation, a compatible family must satisfy $q_n (x_(n + 1)) = x_n$ at every depth.

The completed object consists of all such compatible families. In the category of sets, it is given by

$
  T &= lim_n Q_n \
  &= lr(\{ (x_n)_(n in NN) in prod_(n in NN) Q_n mid(|) q_n(x_(n+1)) = x_n \}).
$

This construction is called an _inverse limit_. It captures the same principle we encountered with formal power series: an infinite object can be determined by a collection of finite approximations, provided those approximations are mutually compatible. Indeed, the ring of formal power series over a coefficient ring $R$ is itself an inverse limit:#footnote[
  *Formal completion.* The inverse-limit representation of $R [[z]]$ is an instance of adic completion. More generally, the completion of a ring $R$ with respect to an ideal $I$ is given by \
  $hat(R)_I = lim_n R slash I^n.$ \
  In our example, the ideal is generated by the formal variable $z$ in the polynomial ring $R [z]$.
]

$
  R [[z]] cong lim_n R [z] slash (z^n).
$

What kinds of lists arise from our inverse limit? A compatible family of observations either eventually confirms the end of a list, in which case every subsequent observation describes the same finite list, or it continues to reveal new elements indefinitely. In the latter case, the observations determine one element of $A$ at every natural-number position, giving us an infinite sequence. Conversely, every finite or infinite list determines such a compatible family. Hence, in the category of sets,

$
  bbox(T cong underbrace(sum_(n in NN) A^n, "finite lists") + underbrace(prod_(n in NN) A, "infinite lists"))
$

Writing $A^*$ for the set of finite lists and $A^NN$ for the set of infinite sequences, we can express this more compactly as $T cong A^* + A^NN$.

There is a pleasing interpretation of this result in terms of completion. Every infinite list can be approximated arbitrarily closely by finite lists: we simply take successively longer prefixes. The inverse limit adds precisely the infinite values suggested by these increasingly detailed observations. In fact, if we equip finite lists with a distance determined by how much of their initial structure they share, the type $A^* + A^NN$ is their metric completion.#footnote[
  *Metric completion of lists.* Let $o_n (x)$ denote the observation of a list $x$ at depth $n$. For distinct lists $x$ and $y$, define \
  $d (x, y) = 2^(- k),$ \
  where $k$ is the greatest depth at which $o_k (x) = o_k (y)$, and let $d (x, x) = 0$. This defines an ultrametric. Finite lists are dense in the space of finite and infinite lists, and every Cauchy sequence determines a compatible family of observations, making the latter space complete. Adámek discusses broader connections between initial algebras, final coalgebras, and completion.
]#cite(<adamekTerminalCoalgebras2019>)

The infinite product in our expression is not another term of the original geometric series. All the terms of a formal power series have finite degrees. Rather, infinite lists emerge from a different way of passing from finite information to an infinite mathematical object.

== Final Coalgebras and Infinite Lists

We have seen that an infinite list can be understood through its finite observations. In functional programming, there is a particularly natural way of describing these observations: instead of constructing the list directly, we provide a rule that tells us how to obtain its next element.

The earlier function `countFrom`, for instance, needs only a current integer to determine both the next element and the state from which the following element will be produced. We can generalize this pattern to a rule that either reports that the list has ended or supplies an element together with a new state. Such a rule has type `s -> Maybe (a, s)`, and it can be turned into a list by the following function:

```haskell
unfoldList :: (s -> Maybe (a, s)) -> s -> List a
unfoldList next s =
  case next s of
    Nothing      -> Nil
    Just (x, s') -> Cons x (unfoldList next s')
```

We recover `countFrom` by choosing `next n = Just (n, n + 1)`. Alternatively, a rule that counts down from a natural number and returns `Nothing` upon reaching zero produces a finite list. The same function describes both kinds of data because each invocation of `next` is responsible for only one step of the observation. To obtain the first $n$ constructors, we need to carry out at most $n$ such steps, regardless of whether the list eventually ends. This is the computational idea behind _productivity_.

Compare `unfoldList` with our earlier `foldList`. A fold tells us how to interpret each constructor once its recursive components have already been interpreted. An unfold tells us how to produce the next constructor together with the states from which its recursive components can subsequently be obtained. In categorical notation, the distinction is strikingly simple:

$
  "Fold:" & F (B) arrow.r.long B, \
  "Unfold:" & S arrow.r.long F (S).
$

The arrows point in opposite directions.

An object $S$ equipped with a morphism $c : S -> F (S)$ is called an $F$_-coalgebra_. For the list functor $F (X) = 1 + A times X$, the morphism $c$ describes exactly the kind of one-step rule accepted by `unfoldList`. Starting from a state $s$, it tells us whether the observation ends or yields an element and a successor state.

Our type $T = A^* + A^NN$ also possesses such a structure. The function

$
  op("out") : T arrow.r.long F (T)
$

examines the first constructor of a list, returning either an indication of termination or its first element and remaining tail. Any rule $c : S -> F (S)$ determines a function $h : S -> T$ that turns each state into the list it describes. This function respects the coalgebraic structures when

$
  op("out") compose h = F (h) compose c.
$

The equation says that unfolding a state and examining the resulting list is equivalent to examining the state directly and unfolding the successor state.

The existence and uniqueness of this function follow from our construction of $T$ as an inverse limit. Every coalgebra determines observations of finite depth: the observation of depth zero tells us nothing, and each successive observation applies the coalgebraic rule once more. These observations are automatically compatible, because forgetting the last step recovers the preceding observation. They therefore determine a unique map into the inverse limit. Any other map satisfying the coalgebra equation must produce the same observation at every depth, and hence must describe exactly the same list.

A coalgebra possessing this universal property is called a _final coalgebra_, denoted by $nu F$. For our list functor, it is constructed from the final chain:#footnote[
  *The final-chain construction.* The formula $nu F cong lim_n F^n (1)$ holds when $F$ preserves the limit of its final chain. For the list functor in our completed category, this follows from the preservation of non-empty connected limits by both $A times -$ and $1 + -$. For the latter, extensivity ensures that a compatible cone has a consistent decomposition into the two sum branches. See Jacobs for an introduction to coalgebra and polynomial functors.
]#cite(<jacobsIntroductionCoalgebra2016>)

$
  bbox(nu F cong lim_n F^n (1))
$

We can now place the two interpretations of recursion side by side.

#table(
  columns: (auto, 1fr, 1fr),
  inset: 0.5em,
  table.header([], [*Initial algebra*], [*Final coalgebra*]),
  [Fundamental operation], [Construction], [Observation],
  [One-step rule], [$F (B) -> B$], [$S -> F (S)$],
  [Starting object], [$0$], [$1$],
  [Chain], [$0 -> F (0) -> dots.c$], [$1 <- F (1) <- dots.c$],
  [Universal construction], [Colimit], [Limit],
  [List values in sets], [$A^*$], [$A^* + A^NN$],
  [Programming operation], [Fold], [Unfold],
)

We can obtain other familiar types by making small changes to the functor. Taking $A = 1$, the final coalgebra of $F (X) = 1 + X$ consists of the ordinary natural numbers together with an additional value $infinity$, representing an observation that never terminates:

$
  mu X. (1 + X) cong NN, wide nu X. (1 + X) cong NN + \{ infinity \}.
$

If we remove the termination constructor altogether, we obtain the functor $G (X) = A times X$. Its initial algebra is the empty type, since there is no way to complete a finite construction. Its final coalgebra, on the other hand, is the type of streams:

$
  mu G cong 0, wide nu G cong A^NN.
$

The difference between the two interpretations is already present in their starting objects. In the initial chain, we begin with $0$, which represents the absence of any constructed value. In the final chain, we begin with $1$, which represents the absence of any distinguishing information about a value. One admits nothing; the other distinguishes nothing. Applying the same functor repeatedly to these two starting points gives rise to two fundamentally different kinds of infinite constructions.

We began this article by taking the algebra in _algebraic data types_ quite literally. A geometric series gave us a representation of lists; a quadratic equation led us to the Catalan numbers. In pursuing these calculations, we discovered the need for a richer algebra of types, one in which infinitely many finite constructions can be assembled into a single object, and compatible finite observations can determine an infinite one.

Perhaps the most interesting thing is that all of this mathematics was concealed in the remarkably modest expression $1 + A times X$. Read as an algebraic expression, it describes the combinatorial structure of lists. Read as a functor, it describes how that structure can be constructed and observed. And depending on how we pass from its finite unfoldings to an infinite object, we obtain either a collection of all finite sequences or a space that also contains every infinite sequence.

The few symbols of a recursive type declaration can carry a surprising amount of mathematics.

#bibliography("references.bib")
