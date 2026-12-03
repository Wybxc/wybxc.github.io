#import "/templates/post.typ": post
#import "/components/web.typ": *
#show: post.with(
  title: "Recursive Algebraic Data Types are Interesting",
  pubDate: datetime(year: 2026, month: 9, day: 30),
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

#aside(
  is-note: true,
)[_Note_: This article originated from some supplementary materials I prepared while serving as a teaching assistant for Introduction to Computing (Honor Class on Functional Programming). As the discussion gradually wandered beyond the scope of the course, I decided to turn it into an independent article.]

One of my favorite things about algebraic data types#footnote[
  See #link("../parametricity/#loc-4")[my previous article on parametricity].
] is how seriously we can take the word _algebraic_. We are accustomed to interpreting a type with two alternative constructors as a sum, and a constructor with multiple arguments as a product. But if these operations really deserve their algebraic names, perhaps we can do something more interesting than merely translating type declarations into algebraic expressions. Can we actually solve equations involving types?

== A Taste of Recursive Algebraic Data Types

The algebra of types allows us to build complicated types out of simple ones through addition, multiplication, and exponentiation. There is, however, an inherent limitation to these operations: starting with finite types and applying a finite number of such operations, we can only obtain another finite type. Recursive data types offer a surprisingly economical way around this limitation. Consider the familiar declaration of a list in Haskell:

```haskell
data List a = Nil | Cons a (List a)
```

Starting from `Nil`, we can apply `Cons` as many times as we like, obtaining finite lists of arbitrary lengths. The two constructors correspond to the two summands of a sum type, while the two arguments of `Cons` form a product type. Writing $A$ for the element type and $L$ for the list type, we obtain the equation

$
  L cong 1 + A times L,
$

where $cong$ denotes a type isomorphism: two types are isomorphic when their values can be converted into one another without losing any information. The constructor `Nil` accounts for the singleton type $1$, and `Cons` accounts for the product $A times L$.

There is something curious about this equation. We ordinarily think of a list as an ordered sequence of elements of some particular length, yet neither sequences nor lengths are mentioned in its recursive declaration. A list is simply an empty value or an element accompanied by another list. Can we recover our familiar understanding of lists by manipulating this equation?

Let us temporarily set aside its type-theoretic meaning and consider an ordinary algebraic equation in a formal variable $z$:

$
  L = 1 + z L.
$

Solving for $L$ gives $L = 1 slash (1 - z)$. Although division is not among our operations on types, the resulting expression has a familiar expansion:

$
  L = frac(1, 1 - z) = 1 + z + z^2 + z^3 + dots.c.
$

Here we interpret the expression as a _formal power series_: an infinite sequence of coefficients indexed by nonnegative powers of a formal variable. Addition combines coefficients of equal degrees, while multiplication collects products of coefficients whose degrees add up to the desired degree. These operations allow us to manipulate infinite series algebraically without assigning a numerical value to $z$. In particular, multiplying the above series by $1 - z$ gives $1$, regardless of any considerations of numerical convergence.

The interesting feature of this expansion is that it involves only sums and products, precisely the operations that we already understand in the algebra of types. More importantly, it no longer refers to $L$ itself. Interpreting its individual terms as types suggests the following representation:

$
  List (A) cong 1 + A + A^2 + A^3 + dots.c.
$

The first summand represents the empty list, the second represents lists with one element, and $A^n$ represents ordered tuples of $n$ elements. The infinite sum collects all possible finite lengths into a single type.#footnote[
  In a dependently typed language, this representation can be expressed as a pair consisting of a natural number and a vector of the corresponding length.
] Indeed, given a finite list, we can record its elements in a tuple and place that tuple in the summand corresponding to its length. Conversely, given a tuple in the $n$-th summand, we can recover the original list by applying `Cons` to its elements and ending with `Nil`. These two operations are inverse to each other, establishing the desired isomorphism.

What makes this calculation interesting is that the algebra has recovered a description of lists that was not explicit in their original declaration. We began with a recursive description, in which a list was defined in terms of another list, and arrived at a description that classifies lists by their lengths. The exponent of each term tells us how many times the recursive constructor has been applied.

For lists, the resulting description is perhaps too familiar to be surprising. Let us try the same technique on a type whose structure is a little less obvious.

== Binary Trees and Catalan Numbers

Consider a binary tree whose non-empty nodes each carry an element of type $A$:

```haskell
data Tree a
  = Empty
  | Node a (Tree a) (Tree a)
```

Unlike a list, a binary tree has two recursive components. Its type equation is therefore $T cong 1 + A times T^2$, giving rise to the formal equation

$
  T = 1 + z T^2.
$

What should we expect from a power series solution to this equation? A tree with $n$ non-empty nodes contains $n$ elements of type $A$, so the term $z^n$ should once again correspond to $A^n$. There is, however, a new ingredient. Whereas a list of a given length has only one possible shape, a binary tree with a given number of nodes can have several different shapes. A tree with two nodes, for instance, may have either a left child or a right child.

This suggests that a solution of the form

$
  T = sum_(n = 0)^infinity c_n z^n
$

might tell us not only how many elements a tree contains, but also how many ways those elements can be arranged into a tree. The coefficient $c_n$ should count the possible shapes of a binary tree with $n$ non-empty nodes.

To see why this works, let $S_n$ denote the set of ordered binary-tree shapes with exactly $n$ non-empty nodes. Every finite binary tree can be separated into two pieces of information: its shape, obtained by erasing its node labels, and its labels, recorded in preorder. Conversely, given the shape and the ordered tuple of labels, we know exactly where each label belongs. We therefore have the type isomorphism

$
  Tree (A) cong sum_(n = 0)^infinity S_n times A^n.
$

The shape of a non-empty tree consists of a root together with two smaller tree shapes. If the left subtree contains $i$ nodes, the right subtree must contain $n - 1 - i$ nodes. Writing $c_n = | S_n |$, this decomposition gives us the recurrence

$
  c_0 = 1, wide c_n = sum_(i = 0)^(n - 1) c_i c_(n - 1 - i) quad (n >= 1).
$

But this is precisely the recurrence obtained by comparing the coefficients of the formal equation $T = 1 + z T^2$. The algebraic equation for the type and the generating-function equation for its shapes agree because they describe the same decomposition: a choice between an empty tree and a combination of a root with two subtrees. A formal power series whose coefficients count combinatorial objects in this way is called an _ordinary generating function_.
#footnote[
  The term “ordinary” distinguishes these generating functions from exponential generating functions, whose coefficients are additionally divided by factorials.
  //  Our calculations can be carried out over the rational numbers.
]

We could now solve the quadratic equation and expand the resulting square root. There is, however, a more systematic technique for extracting coefficients from recursively defined power series: the _Lagrange inversion formula_. Suppose $U (z) = z phi (U (z))$, where $U$ has zero constant coefficient and $phi (0) != 0$. Then, for $n >= 1$,

$
  [z^n] U (z) = frac(1, n) [t^(n - 1)] phi (t)^n,
$

where $[z^n] U (z)$ denotes the coefficient of $z^n$ in $U (z)$. The formula is particularly useful in our situation because it lets us extract the coefficients of $U$ directly from the expression that defines it.

Setting $U = T - 1$ transforms our tree equation into $U = z (1 + U)^2$. Applying Lagrange inversion with $phi (t) = (1 + t)^2$, we obtain

$
  [z^n] U (z) & = frac(1, n) [t^(n - 1)] (1 + t)^(2 n) \
              & = frac(1, n) binom(2 n, n - 1) \
              & = frac(1, n + 1) binom(2 n, n).
$

Adding back the constant term gives us the complete generating function:

$
  T & = sum_(n = 0)^infinity frac(1, n + 1) binom(2 n, n) z^n \
    & = 1 + z + 2 z^2 + 5 z^3 + 14 z^4 + dots.c.
$

The numbers that have appeared in our calculation are the famous _Catalan numbers_,

$
  C_n = frac(1, n + 1) binom(2 n, n).
$

Returning to the algebra of types, we can now write

$
  Tree (A) cong 1 + A + 2 A^2 + 5 A^3 + 14 A^4 + dots.c,
$

where $n B$ denotes the sum of $n$ copies of the type $B$. The coefficient $5$ in $5 A^3$, for example, accounts for the five possible shapes of an ordered binary tree with three non-empty nodes.

// #let tree-shape-description = "Five rooted binary trees: a left-left chain, a left-right chain, a root with two children, a right-left chain, and a right-right chain."

// #figure(
//   web(
//     invert(render(box(width: 15em, height: 2.6em, {
//       let trees = (
//         ((-1, 1, 0), (-2, 2, 1)),
//         ((-1, 1, 0), (0, 2, 1)),
//         ((-1, 1, 0), (1, 1, 0)),
//         ((1, 1, 0), (0, 2, 1)),
//         ((1, 1, 0), (2, 2, 1)),
//       )
//       for (index, children) in trees.enumerate() {
//         let origin = (3 * index + 1.5) * 1em
//         let nodes = (
//           ((origin, 0.3em),)
//             + children.map(((x, depth, _)) => (
//               origin + x * 0.52em,
//               0.3em + depth * 0.95em,
//             ))
//         )
//         for (child, (_, _, parent)) in children.enumerate(start: 1) {
//           place(top + left, line(start: nodes.at(parent), end: nodes.at(child), stroke: 0.075em))
//         }
//         for (x, y) in nodes {
//           place(top + left, dx: x - 0.15em, dy: y - 0.15em, circle(radius: 0.15em, fill: black))
//         }
//       }
//     }))),
//     render: body => html.span(role: "img", aria-label: tree-shape-description, body),
//   ),
//   caption: [The five ordered binary-tree shapes with three non-empty nodes, corresponding to the term $5 A^3$. Empty children are omitted.],
//   alt: tree-shape-description,
// )

There was no explicit enumeration of tree shapes in our Haskell declaration, nor was there any mention of binomial coefficients. Nevertheless, the declaration contained enough information to determine them. Addition records alternative constructions, multiplication records independent choices of components, and recursion allows these constructions to be repeated at arbitrarily large scales. Passing to a generating function makes this information accessible to ordinary algebraic manipulation.

An algebraic data type can thus be read as a combinatorial specification. What describes a data structure to a programmer describes a family of combinatorial objects to a mathematician.

== Formal Parameters and Completion

When we began our discussion of recursive types, we chose lists as our first example. Why not start with an even simpler recursive type, the natural numbers?

```haskell
data Nat = Zero | Succ Nat
```

Reading this declaration algebraically gives us $N cong 1 + N$. Following our previous approach, we might try to solve the corresponding formal equation

$
  N = 1 + N.
$

Unfortunately, subtracting $N$ from both sides leaves us with $0 = 1$. Our algebraic trick, which worked so beautifully for lists and binary trees, seems to fail for the simplest recursive data type of all.

What distinguishes the natural numbers from our previous examples? In both lists and binary trees, every application of a recursive constructor introduces an element of type $A$. The exponent of the corresponding formal variable therefore remembers something about the construction of a value: how many elements have been introduced. Natural numbers carry no such elements, but they possess an equally natural notion of size: the number of times `Succ` has been applied. We can introduce a formal variable to record this quantity, giving each application of `Succ` a weight of $z$. Our equation becomes

$
  N = 1 + z N,
$

whose solution is once again the geometric series $N = 1 + z + z^2 + dots.c$. Each coefficient is $1$, telling us that there is exactly one natural number constructed with any given number of successors. Interpreting each of these coefficients as a singleton type, and retaining the distinction between different sizes, we obtain

$
  NN cong 1 + 1 + 1 + dots.c.
$

The natural numbers are, after all, lists whose elements carry no information. Each list is distinguished solely by its length.

This example reveals the role of the formal variable in our calculations. It allows us to organize recursive values according to their sizes, an organization known as a _grading_. More precisely, a graded set consists of a family of sets $(S_n)_(n in NN)$, where $S_n$ contains the objects of size $n$. Disjoint union combines objects of the same size, while Cartesian product adds the sizes of its components. When each $S_n$ is finite, these two operations correspond exactly to the addition and multiplication of ordinary generating functions. The formal variable makes this additional structural information available to algebra: although the ungraded equation $N = 1 + N$ is unsolvable in a field, the graded equation has a well-defined formal power series solution.

There is, however, a more fundamental peculiarity in the expressions we have obtained. We began with an algebra of types that allows us to form sums and products, yet our calculations have led us to expressions involving infinitely many summands. The natural number type requires a countably infinite sum of singleton types, and the list type requires a countably infinite sum of finite products. Our algebraic calculations have taken us beyond the operations with which we started.

Something similar happens elsewhere in mathematics. Rational numbers support the ordinary operations of arithmetic, yet a sequence of rational numbers can converge towards a value that is not itself rational. By passing from the rationals to the reals, we obtain a richer system in which such limits exist, while preserving the arithmetic we already had.

Rather than regarding infinite sums of types as a defect of our calculations, let us ask what kind of algebra of types would make them meaningful. We would like to enlarge our collection of types so that the constructions suggested by recursive equations become available, without changing the meaning of our existing type operations. In other words, we would like a _completion_ of the algebra of types.

== A Categorical Completion of the Type Algebra

The algebra of types has a natural formulation in category theory. A category with finite products, finite coproducts, and exponentials is called a _bicartesian closed category_ (BiCCC). Its objects represent types, and its morphisms represent functions. The familiar operations of the type algebra then acquire the following categorical interpretations:

#table(
  columns: (1fr, 1fr),
  inset: 0.5em,
  [*Type expression*], [*Categorical interpretation*],
  [$0$], [Initial object],
  [$1$], [Terminal object],
  [$A + B$], [Coproduct],
  [$A times B$], [Product],
  [$B^A$], [Exponential object],
)

These structures are closely related. For instance, the existence of exponential objects means that functions from $X times A$ to $B$ correspond naturally to functions from $X$ to $B^A$, a correspondence known to functional programmers as currying. Categorically, this makes $A times -$ a left adjoint, which means that multiplication by a fixed type preserves coproducts. The familiar distributive law follows from this relationship:

$
  A times (B + C) cong A times B + A times C.
$

The category of finite sets is a perfectly good example of a BiCCC. We can form the sum of two finite sets, the product of two finite sets, and the set of all functions between them. Nevertheless, no finite set can represent the infinite sum $1 + 1 + 1 + dots.c$. The ordinary operations of the type algebra are therefore insufficient to guarantee the existence of the objects suggested by our recursive equations.

Suppose we have a small BiCCC $cal(C)$ and would like to embed it into a larger category that admits arbitrary small limits and colimits. A natural candidate is the category of _presheaves_ on $cal(C)$,

$
  PSh (cal(C)) = [cal(C)^(upright("op")), bold("Set")].
$

A presheaf assigns a set of values $H (X)$ to each object $X$ of $cal(C)$. Given a morphism $f : Y -> X$, it also provides a restriction map $H (f) : H (X) -> H (Y)$, respecting identities and compositions. We can think of $H (X)$ as a collection of values parameterized by $X$, with restriction corresponding to a change of parameters. An ordinary type $A$ gives rise to such a presheaf in a particularly natural way: its values parameterized by $X$ are simply the functions $X -> A$. This interpretation of types as collections of parameterized values is known as the _Yoneda embedding_:
// #cite(<macLaneCategoriesWorkingMathematician1998>)

$
  y : cal(C) arrow.r.long PSh (cal(C)), wide y (A) = cal(C) (-, A).
$

The Yoneda lemma tells us that natural transformations from $y (A)$ to any presheaf $H$ correspond exactly to elements of $H (A)$. In particular, natural transformations from $y (A)$ to $y (B)$ correspond exactly to morphisms from $A$ to $B$. Thus, although we have considerably enlarged our collection of objects, the relationships between the original types remain unchanged. The embedding also preserves products and exponentials: pairing parameterized values is equivalent to parameterizing pairs, and currying parameterized functions is equivalent to parameterizing curried functions.

At first sight, this seems to be precisely the completion we were looking for. The category of presheaves provides the infinite constructions missing from our original type algebra, and the Yoneda embedding preserves much of its structure. There is, however, one rather interesting obstacle: the embedding does not generally preserve sums.

To understand why, let us examine the two sides of the desired isomorphism $y (A + B) cong y (A) + y (B)$ at a parameter object $X$:

$
        y (A + B) (X) & = cal(C) (X, A + B), \
  (y (A) + y (B)) (X) & = cal(C) (X, A) + cal(C) (X, B).
$

A function from $X$ to $A + B$ may choose a different summand for each of its inputs. An element of the second expression, on the other hand, must be either a function from $X$ to $A$ or a function from $X$ to $B$. The choice of summand is made once for the entire parameter object. To see the difference, consider the following ordinary Haskell function:

```haskell
choose :: Bool -> Either () ()
choose False = Left ()
choose True  = Right ()
```

The function `choose` cannot be regarded as a choice between a function into the left summand and a function into the right summand, because it uses both summands depending on its input. The pointwise sum of presheaves therefore captures only one particular kind of function into a sum type.

The difficulty suggests its own solution. Although `choose` does not make a uniform choice over its entire domain, it does make a uniform choice on each of two smaller pieces: the singleton containing `False` and the singleton containing `True`. If we can decompose the parameter object into pieces on which the choice of summand is uniform, we can describe the function separately on those pieces and then assemble the descriptions into a function on the whole object.

This familiar property of sum types is captured by the categorical notion of _extensivity_.
// #cite(<carboniExtensiveDistributiveCategories1993>)
An extensive category has disjoint, pullback-stable coproducts whose decompositions correspond to morphisms into coproducts. In particular, a morphism $f : X -> A + B$ determines a decomposition

$
  X cong X_A + X_B,
$

such that the restriction of $f$ to $X_A$ factors through $A$, and its restriction to $X_B$ factors through $B$. In the category of sets, these pieces are simply the inverse images of the two summands. Extensivity allows us to retain this interpretation of sum types in a more abstract categorical setting.

Let us therefore assume that our original category $cal(C)$ is extensive. We regard each finite coproduct decomposition of an object as a _cover_ of that object. Since extensivity allows these decompositions to be pulled back and refined, they determine a Grothendieck topology $J$. A _sheaf_ for this topology is a presheaf whose values on an object can be reconstructed uniquely from values on the pieces of a covering decomposition. Concretely, for every finite coproduct decomposition, the restriction maps must induce a bijection

$
  H (X_1 + dots.c + X_n) cong H (X_1) times dots.c times H (X_n).
$

The empty decomposition also requires $H (0)$ to be a singleton. Sheaves therefore allow us to describe a parameterized value piece by piece, combining those local descriptions into a single global value. Given an arbitrary presheaf, the universal construction that equips it with this gluing property is called _sheafification_.
// #cite(<stacksProjectSheafification>)

We can now complete our original type algebra through the following construction:

$
  cal(C) ->^(y) PSh (cal(C)) ->^(a) Sh (cal(C), J),
$

where $a$ denotes sheafification. Let $cal(E) = Sh (cal(C), J)$ and $I = a compose y$. To understand why $I$ preserves the original type operations, first observe that a representable presheaf $y (B)$ already satisfies the sheaf condition. Indeed, a morphism from a coproduct into $B$ is uniquely determined by its restrictions to the individual summands, by the very definition of a coproduct. Sheafification therefore leaves representable presheaves unchanged, and the composite embedding remains fully faithful.

The preservation of sums now follows directly from the sheaf condition. Given any sheaf $H$, the Yoneda lemma gives us the first and last isomorphisms in the following calculation:

$
  cal(E) (I (A + B), H) & cong H (A + B) \
                        & cong H (A) times H (B) \
                        & cong cal(E) (I (A), H) times cal(E) (I (B), H).
$

The middle isomorphism is precisely the sheaf condition. Together, these isomorphisms establish the universal property of a coproduct, so $I (A + B) cong I (A) + I (B)$. The empty cover similarly ensures that the empty type is preserved.

Products and exponentials are preserved as well. The product of two representable presheaves represents the product of their objects. For exponentials, a parameterized function from $y (A)$ to $y (B)$ corresponds to a natural transformation from $y (X) times y (A)$ to $y (B)$. Using the Yoneda lemma and currying in $cal(C)$, we obtain

$
  (y (B)^(y (A))) (X) & cong op("Nat") (y (X) times y (A), y (B)) \
                      & cong cal(C) (X times A, B) \
                      & cong cal(C) (X, B^A).
$

Thus the presheaf exponential is itself representable, and consequently is a sheaf. Its universal property continues to hold among sheaves.

The resulting category $cal(E)$ is a Grothendieck topos. In particular, it is again bicartesian closed and admits all small limits and colimits.
// #cite(<macLaneMoerdijkSheavesGeometryLogic1992>)
We have obtained a larger algebra of types that preserves all the original operations, including the freedom of a function to choose different sum branches for different inputs. The infinite sums suggested by our earlier calculations now describe objects in this completed category.

In fact, if we begin with the category of finite sets, the construction recovers the category of all sets. Every finite set is a finite coproduct of singletons, so a sheaf $H$ on finite sets is entirely determined by the set $H (1)$: its values on an $n$-element set are precisely the $n$-tuples of elements of $H (1)$, with restriction maps given by precomposition. Our most familiar model of types can therefore itself be obtained by completing a finite algebra of types.

== Finite Construction and Initial Algebras

Now that infinite sums are available, let us return to the recursive definition of a list. Earlier, we obtained the expression

$
  List (A) cong sum_(n = 0)^infinity A^n
$

by manipulating a formal power series. There is also a natural way to arrive at this infinite sum directly from the recursive definition itself. Suppose we begin with no lists at all. Applying the constructors once allows us to obtain the empty list, but nothing else. Applying them again allows us to prepend an element to the empty list, obtaining lists of length one. Repeating this process gives us lists of successively greater lengths, with each stage containing all the lists constructed at the earlier stages.

Let $F (X) = 1 + A times X$. Besides forming a new type from an existing one, this expression also tells us how to extend a function on the recursive argument to a function on the entire structure. Given $h : X -> Y$, we can leave the empty branch and the element of $A$ untouched, applying $h$ only to the recursive component. In this way, $F$ acts on both objects and morphisms, preserving identities and compositions. Such an operation on a category is called a _functor_.

Starting from the empty type and repeatedly applying $F$, we obtain a chain of construction stages:

$
  0 arrow.r.long F (0) arrow.r.long F^2 (0) arrow.r.long F^3 (0) arrow.r.long dots.c,
$

or, expanding the individual expressions,

$
  0 arrow.r.long 1 arrow.r.long 1 + A arrow.r.long 1 + A + A^2 arrow.r.long dots.c.
$

The first arrow is the unique morphism $0 -> F (0)$, and each subsequent arrow is obtained by applying $F$ to the preceding one. These arrows preserve the values that have already been constructed. Writing $D_n = F^n (0)$, the stage $D_n$ contains lists of length strictly less than $n$.

The completed list type should collect all these stages, identifying every list with its unchanged copies in the subsequent stages. This is precisely the categorical construction known as a _colimit_. A colimit assembles a diagram of objects into a single object in such a way that compatible morphisms from the objects of the diagram determine a unique morphism from the assembled object. In our case, we have

$
  M = colim_n F^n (0) cong sum_(n = 0)^infinity A^n.
$

The isomorphism follows from the fact that each stage is a finite sum of powers of $A$, with the connecting arrows including those summands unchanged into the next stage. The colimit collects precisely one copy of every summand.

The universal property of this construction tells us something beyond which values inhabit the resulting type. It tells us how to define functions on those values. A function on the completed list type is determined by a compatible family of functions on lists of bounded lengths. In functional programming, we make use of this principle whenever we define a function by structural recursion. Consider the familiar fold:

```haskell
foldList :: b -> (a -> b -> b) -> List a -> b
foldList z step Nil = z
foldList z step (Cons x xs) =
  step x (foldList z step xs)
```

To interpret a list, we need only specify how to interpret its constructors: a value for `Nil`, and an operation for `Cons`, assuming that the tail has already been interpreted. Together, these two operations form a function $b : F (B) -> B$. More generally, an object $B$ equipped with such a morphism is called an $F$_-algebra_. The constructor function $alpha : F (M) -> M$ makes our list type into an algebra as well.

A morphism $h : M -> B$ between these algebras must respect their interpretations of the constructors, which is expressed by the equation

$
  h compose alpha = b compose F (h).
$

In other words, constructing a list and then interpreting it must give the same result as interpreting its recursive component first and subsequently applying the corresponding operation of the target algebra. For lists, this equation is exactly the pair of defining equations of `foldList`.

Why does every algebra $b : F (B) -> B$ determine a unique such morphism? We can interpret the construction stages one at a time. At stage zero, there is nothing to interpret, so we take the unique morphism $h_0 : 0 -> B$. At each subsequent stage, we interpret its recursive components using the preceding morphism and then apply the target algebra, giving $h_(n + 1) = b compose F (h_n)$. The resulting morphisms agree along the connecting arrows of the construction chain. By the universal property of the colimit, they determine a unique morphism $h : M -> B$, and its behavior on the constructors satisfies the required equation.

An $F$-algebra possessing this universal property is called an _initial algebra_: it admits a unique algebra morphism into every other $F$-algebra. We denote its underlying object by $mu F$. The construction we have just described works whenever the functor $F$ preserves the colimit of its initial chain. This condition holds for the finite polynomial functors considered here: products with fixed objects preserve colimits, finite products preserve filtered colimits in a Grothendieck topos, and the coproduct operations preserve the relevant chain colimits.#footnote[
  For binary trees, the stages of the initial chain bound tree height rather than node count. Every finite tree nevertheless appears at some finite stage.
] We therefore obtain the general construction

$
  mu F cong colim_n F^n (0).
$

This universal property resolves something that our earlier algebraic calculations left open. A recursive type equation can admit more than one solution. For instance, both the ordinary natural numbers and the natural numbers with an additional element $infinity$ admit a decomposition of the form $X cong 1 + X$, provided that successor maps $infinity$ back to itself in the latter case. Yet the additional element prevents the second type from satisfying initiality: an algebra morphism into the ordinary natural numbers would have to assign $infinity$ some natural number satisfying $h (infinity) = h (infinity) + 1$, which is impossible.

The initial algebra thus captures what it means for a type to consist precisely of the values generated by its constructors. It determines not only how those values are organized, but also the principle by which they can be interpreted. Our formal power series revealed the combinatorial structure of recursive data; the initial algebra reveals the computational significance of that structure.

== Keeping the Remainder

Our discussion began with the geometric series

$
  frac(1, 1 - z) = 1 + z + z^2 + dots.c.
$

There is a small detail in this familiar identity that we have so far overlooked. In elementary mathematics, we usually establish it by examining a finite sum together with its remainder:

$
  frac(1, 1 - z) = 1 + z + dots.c + z^(n - 1) + frac(z^n, 1 - z).
$

When $z$ is a real number satisfying $| z | < 1$, the remainder approaches zero as $n$ tends to infinity. In formal power series, a similar phenomenon occurs: as the degree of the remainder increases, it eventually ceases to affect any fixed finite collection of coefficients. In both cases, the infinite series is obtained through a suitable notion of convergence.

What, then, does the remainder represent in the algebra of types?

Let us unfold our list equation twice:

$
  L & cong 1 + A times L \
    & cong 1 + A times (1 + A times L) \
    & cong 1 + A + A^2 times L.
$

The three summands describe three possible outcomes of inspecting the first two constructors of a list. Either the list is empty, or it contains one element and then ends, or it contains two elements followed by a tail that we have yet to inspect. The last summand, $A^2 times L$, is precisely the type-theoretic counterpart of the remainder of the geometric series. More generally, after $n$ unfoldings, we obtain

$
  L cong underbrace(sum_(k < n) A^k, "completed lists") + underbrace(A^n times L, "remainder").
$

For any particular finite list, sufficiently many unfoldings will eventually reveal its end. Yet, provided that $A$ has at least one inhabitant, there is no uniform number of unfoldings after which the remainder disappears for all lists: however far we unfold the equation, there are always longer lists. The remainder is not becoming smaller in terms of the number of values it contains. Instead, each successive unfolding separates another collection of completed lists from the remainder.

More interestingly, Haskell allows us to define lists for which the remainder never disappears. Its lazy evaluation strategy makes it possible to produce the constructors of a list on demand, as in the following definition:#footnote[
  Lazy evaluation also admits partially defined lists, such as a list with a defined head and an undefined tail. Such values are studied in domain-theoretic models of Haskell.
]

```haskell
countFrom :: Integer -> List Integer
countFrom n = Cons n (countFrom (n + 1))
```

Starting from $7$, this definition produces the sequence $7, 8, 9, dots$. No finite number of unfoldings reveals a `Nil`, yet each unfolding provides meaningful information about the list. To obtain its first element, we need only evaluate its first constructor; to obtain its second element, we inspect the tail once more. We can continue this process for as long as we wish without ever completing the construction of the entire list.

The remainder has acquired a new significance. Rather than being a collection of values that have yet to appear in our construction, it represents the portion of a particular value that we have yet to observe. For a finite list, successive observations eventually reveal a complete constructor expression. For an infinite list, they continue to reveal more information without ever reaching such an expression. The completed summands of the geometric series describe every possible finite list, but an infinite list remains in the remainder at every finite depth.

Perhaps we can understand these infinite values by retaining the information revealed at each unfolding, rather than by attempting to eliminate the remainder.

== A Limit of Finite Observations

Formal power series already offer us an example of how an infinite mathematical object can be understood through successive approximations. Consider the series $1 + 2 z + 3 z^2 + dots.c$. We can examine its coefficients through increasingly detailed truncations:

$
  1, wide 1 + 2 z, wide 1 + 2 z + 3 z^2, wide dots
$

Each truncation tells us a little more about the series, and we can recover every earlier truncation simply by discarding the additional coefficients. Conversely, any family of mutually compatible truncations determines a unique formal power series, since every coefficient is eventually revealed and remains unchanged thereafter.

For lists, we can adopt a similar approach. Rather than asking which lists can be constructed within a given number of constructor applications, let us ask what can be learned about a list by inspecting a given number of constructors.

Consider the finite list $[7, 9]$. Before examining anything, we know nothing about its contents. After examining its first constructor, we know that its first element is $7$, but its tail remains unknown. The second observation reveals $9$, and the third confirms that the list ends there. Compare this with the observations of the infinite sequence $7, 9, 11, dots$:

#table(
  columns: (auto, 1fr, 1fr),
  inset: 0.5em,
  [*Depth*], [*Finite list*], [*Infinite list*],
  [0], [$[thin ?]$], [$[thin ?]$],
  [1], [$[7, thin ?]$], [$[7, thin ?]$],
  [2], [$[7, 9, thin ?]$], [$[7, 9, thin ?]$],
  [3], [$[7, 9]$], [$[7, 9, 11, thin ?]$],
  [4], [$[7, 9]$], [$[7, 9, 11, 13, thin ?]$],
  [$dots.v$], [$dots.v$], [$dots.v$],
)

Here the question mark denotes an unexamined tail. In particular, the observation $[7, 9, thin ?]$ differs from the completed list $[7, 9]$: the former tells us that the list contains at least two elements, whereas the latter additionally tells us that there are no more elements. Knowing a prefix and knowing that it constitutes the entire list are different pieces of information.

We can obtain the type of these observations directly from the finite expansion of our list functor:

$
  F^n (X) cong sum_(k < n) A^k + A^n times X.
$

When constructing finite lists, we substituted the empty type $0$ for $X$, thereby excluding any constructor expression whose recursive component had not yet been constructed. When observing a list, however, we have no reason to exclude the final summand: its recursive component exists, but we have not examined it. The singleton type $1$, whose sole inhabitant carries no distinguishing information, provides a natural representation of this unexamined component. Thus the type of observations of depth $n$ is

$
  Q_n = F^n (1) cong sum_(k < n) A^k + A^n.
$

Curiously, these are exactly the same type expressions that appeared in our construction of finite lists. Recall that $D_n = F^n (0)$. We have $Q_n cong D_(n + 1)$, since both objects are described by the sum of powers of $A$ from $0$ to $n$. In one case, however, the last summand represents complete lists of length $n$; in the other, it represents observations of lists containing at least $n$ elements.

The distinction becomes particularly clear when we examine the maps connecting successive stages. During construction, we move from a smaller collection of values to a larger one, preserving everything that has already been constructed. During observation, a more detailed observation can be turned into a less detailed one by forgetting the information obtained in the last step. We therefore obtain two chains with the same stage objects, up to isomorphism, but with different connecting morphisms:

$
  "Construction:" & 1 & arrow.r.long & 1 + A & arrow.r.long & 1 + A + A^2 \
   "Observation:" & 1 & arrow.l.long & 1 + A & arrow.l.long & 1 + A + A^2
$

The difference between constructing a collection of values and refining our knowledge of a value is not necessarily reflected in the individual stage objects. It is reflected in the relationships between them.

Let $q_n : Q_(n + 1) -> Q_n$ be the morphism that forgets the last observation. Formally, $q_0$ is the unique morphism from $F (1)$ to the terminal object $1$, and the remaining morphisms are defined by $q_(n + 1) = F (q_n)$. A family of observations $(x_n)_n$ describes a single list only when these observations agree, which means that $q_n (x_(n + 1)) = x_n$ at every depth.

This gives us another way to pass from finite approximations to an infinite object. In the category of sets, we can collect all compatible families of observations into the set

$
  T = lr(\{ (x_n)_(n in NN) in prod_(n in NN) Q_n mid(|) q_n(x_(n+1)) = x_n " for every " n \}).
$

This construction is called an _inverse limit_, written $T = lim_n Q_n$. Whereas a colimit allows compatible morphisms from the individual stages to be assembled into a morphism from the completed object, a limit allows compatible morphisms into the stages to be assembled into a morphism into the completed object. For our observations, this means that specifying compatible observations of every finite depth is equivalent to specifying a value of $T$.

The formal power series with which we began can themselves be understood in precisely this way. Given a coefficient ring $R$, the quotient ring $R [z] slash (z^n)$ records the coefficients of degrees strictly less than $n$, with higher-degree terms discarded. The quotient maps give us a chain of increasingly detailed truncations, and the ring of formal power series is their inverse limit:#footnote[
  This construction is an instance of _adic completion_, a method of completing a ring with respect to the successive powers of an ideal.
]

$
  R [[z]] cong lim_(n >= 1) R [z] slash (z^n).
$

We have encountered two different ways of completing an algebraic structure through a sequence of approximations. For formal power series, the completion consists of compatible collections of coefficients; for lists, it consists of compatible observations of constructors. What kinds of lists does the latter completion contain?

A compatible family of observations either eventually confirms the end of a list or continues to reveal new elements indefinitely. In the first case, every subsequent observation describes the same finite list. In the second, the observations determine one element of $A$ at every natural-number position, giving us an infinite sequence. Conversely, every finite or infinite list determines such a compatible family. Hence, in the category of sets,

$
  T cong underbrace(sum_(n in NN) A^n, "finite lists") + underbrace(prod_(n in NN) A, "infinite lists").
$

Writing $A^*$ for the set of finite lists and $A^NN$ for the set of infinite sequences, we obtain the compact expression

$
  T cong A^* + A^NN.
$

There is another beautiful way of interpreting this result. We can regard two lists as close to one another when they agree to a considerable observation depth. More precisely, if two distinct lists have identical observations up to depth $k$, but disagree at depth $k + 1$, we assign them a distance of $2^(- k)$. Identical lists have distance zero. This defines an _ultrametric_, a metric satisfying the stronger triangle inequality $d (x, z) <= max (d (x, y), d (y, z))$. Every infinite list can then be approximated arbitrarily closely by finite lists: simply take successively longer prefixes. Conversely, a Cauchy sequence of finite lists must eventually stabilize at each finite observation depth, thereby determining a compatible family of observations. The space of finite and infinite lists is consequently the metric completion of the space of finite lists.#cite(<adamekTerminalCoalgebras2019>)

The infinite product $A^NN$ is not another term of our original geometric series, whose terms all have finite degrees. It arises from a different way of passing from finite approximations to an infinite object. By assembling finite constructions, we obtained all finite lists. By reconciling finite observations, we have obtained both finite and infinite ones.

== Final Coalgebras and Infinite Lists

We have seen that a finite or infinite list can be determined by its successive observations. In functional programming, there is a particularly natural way to specify such observations: instead of constructing the entire list, we provide a rule that tells us how to obtain its next constructor.

Our earlier function `countFrom`, for instance, needs only a current integer to determine both the next element and the state from which the following element will be produced. We can generalize this pattern to any rule that either reports that the list has ended or supplies an element together with a new state. Such a rule has type `s -> Maybe (a, s)`, and it can be turned into a list by the following function:

```haskell
unfoldList :: (s -> Maybe (a, s)) -> s -> List a
unfoldList next s =
  case next s of
    Nothing      -> Nil
    Just (x, s') -> Cons x (unfoldList next s')
```

We recover `countFrom` by choosing `next n = Just (n, n + 1)`. Alternatively, a rule that counts down from a natural number and returns `Nothing` upon reaching zero produces a finite list. Both kinds of data can be described by the same function because each invocation of `next` is responsible for only one step of the observation. If the rule can produce each next constructor in a finite amount of time, then any requested finite prefix can be obtained in a finite amount of time. This property, known as _productivity_, is what makes infinite data computationally accessible.

Compare `unfoldList` with our earlier `foldList`. A fold specifies how to interpret each constructor once its recursive components have been interpreted. An unfold specifies how to produce the next constructor together with the states from which its recursive components can subsequently be obtained. In categorical notation, the distinction is strikingly simple:

$
    "Fold:" & F (B) arrow.r.long B, \
  "Unfold:" & S arrow.r.long F (S).
$

Just as an object $B$ equipped with a morphism $b : F (B) -> B$ is called an $F$-algebra, an object $S$ equipped with a morphism $c : S -> F (S)$ is called an $F$_-coalgebra_. For our list functor $F (X) = 1 + A times X$, such a morphism describes precisely the kind of one-step rule accepted by `unfoldList`.

Our type $T$ of finite and infinite lists also possesses a coalgebraic structure. The observation function $op("out") : T -> F (T)$ inspects the first constructor of a list, returning either an indication of termination or its first element and remaining tail. Any coalgebra $c : S -> F (S)$ should determine a function $h : S -> T$ that turns each state into the list it describes. The condition that this function respects the coalgebraic structures is

$
  op("out") compose h = F (h) compose c.
$

The equation says that unfolding a state into a list and then examining that list gives the same result as examining the state directly and subsequently unfolding the successor state. It captures the behavior of `unfoldList` in the same way that our earlier algebra equation captured the behavior of `foldList`.

The existence and uniqueness of this function follow from the construction of $T$ as an inverse limit. Every coalgebra determines observations of finite depth: the observation of depth zero is given by the unique morphism $o_0 : S -> 1$, and each successive observation applies the coalgebraic rule once more, giving $o_(n + 1) = F (o_n) compose c$. These observations are automatically compatible with the connecting morphisms of the observation chain. The universal property of the limit therefore determines a unique morphism $h : S -> T$. Its behavior on every finite observation is fixed by the coalgebraic rule, and any other morphism satisfying the required equation must agree with it at every depth.

An $F$-coalgebra possessing this universal property is called a _final coalgebra_: it admits a unique coalgebra morphism from every other $F$-coalgebra. We denote its underlying object by $nu F$. As with the initial-chain construction, the categorical construction requires $F$ to preserve the relevant limit. For our list functor, this holds in the completed category $cal(E)$: multiplication by $A$ preserves nonempty connected limits, and extensivity allows a compatible family of morphisms into a sum to be decomposed consistently according to its sum branches.#cite(<jacobsIntroductionCoalgebra2016>) Consequently,

$
  nu F cong lim_n F^n (1).
$

We can now place the two interpretations of recursion side by side:

#table(
  columns: (auto, 1fr, 1fr),
  inset: 0.5em,
  [], [*Initial algebra*], [*Final coalgebra*],
  [Fundamental operation], [Construction], [Observation],
  [One-step rule], [$F (B) -> B$], [$S -> F (S)$],
  [Starting object], [$0$], [$1$],
  [Chain], [$0 -> F (0) -> dots.c$], [$1 <- F (1) <- dots.c$],
  [Universal construction], [Colimit], [Limit],
  [Lists in sets], [$A^*$], [$A^* + A^NN$],
  [Programming operation], [Fold], [Unfold],
)

By making small changes to the functor, we can obtain other familiar types. Taking $A = 1$, the initial algebra of $F (X) = 1 + X$ consists of the ordinary natural numbers, while its final coalgebra additionally contains the value $infinity$, representing an observation that never terminates:

$
  mu X. (1 + X) & cong NN, \
  nu X. (1 + X) & cong NN + \{ infinity \}.
$

If we remove the termination constructor altogether, we obtain the functor $G (X) = A times X$. Its initial algebra is the empty type, since there is no way to complete a finite construction. Its final coalgebra, on the other hand, is the type of streams:

$
  mu G & cong 0, \
  nu G & cong A^NN.
$

The difference between the two interpretations is already present in their starting objects. In the initial chain, we begin with $0$, representing the absence of any constructed value. In the final chain, we begin with $1$, representing the absence of any distinguishing information about a value. One admits nothing; the other distinguishes nothing. Applying the same functor repeatedly to these two objects gives rise to two different ways of understanding recursive data.

We began this article by taking the algebra in _algebraic data types_ quite literally. A geometric series recovered the familiar representation of lists as finite sequences, and a quadratic equation led us to the Catalan numbers. These calculations then prompted a question about the algebra of types itself: by completing it, could we make the infinite expressions suggested by recursive definitions into meaningful mathematical objects?

The completion gave us more than the infinite sums we originally sought. It allowed us to distinguish two ways in which an infinite structure may arise from finite ones. A recursive type may collect all the values that can be constructed in finitely many steps, or it may collect all the behaviors that can be observed through arbitrarily many finite steps. The former gives us a principle of structural recursion; the latter gives us a principle of productive computation.

That such a wealth of mathematical structure can emerge from a declaration as modest as `data List a = Nil | Cons a (List a)` is, to me, one of the most delightful things about algebraic data types.

#bibliography("references.bib")
