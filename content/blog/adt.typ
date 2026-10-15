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

#aside(
  is-note: true,
)[_Note_: This article was written while I was serving as a teaching assistant and preparing supplementary materials for Introduction to Computing (Honor Class on Functional Programming). Considering the content too advanced for the course, I decided to separate it out and publish it as an independent blog post.]

Today we are going to talk about *recursive algebraic data types*. As the name suggests, they provide an algebraic representation#footnote[
  As for the term "algebraic data type" (ADT), refer to #link("../parametricity/#loc-4")[my previous article].
] of recursive data types.

== A Taste of Recursive Algebraic Data Types

In algebraic data types, operations such as the multiplication, addition, and exponentiation of types allow us to build complex structures out of elementary types.
However, these operations carry an inherent limitation: beginning with finite types and applying a finite number of operations will inevitably yield another finite type. Yet in programming, we frequently encounter infinite structures, such as the `List` type, whose values can grow unbounded despite being generated through a finite set of constructors. How can we characterize such types algebraically?

Recall the definition of `List` in Haskell:

```haskell
data List a = Nil | Cons a (List a)
```

Here `a` is the element type, and a *constructor* is an operation that builds a value of the declared type. `Nil` builds a list without arguments; `Cons` builds one from an element and another list. The `|` separates these two alternatives.

Because `List a` appears within its own definition, it is known as a *recursive type*. When encountering this definition for the first time, one might naturally wonder: how can such a formulation represent what we commonly think of as a "list"?
Ordinarily, we conceive of a list as an ordered sequence of elements whose length can be inspected; these properties may not seem immediately apparent from a pair of self-referential constructors.
Yet this recursive declaration is, in fact, a faithful representation of the list concept.
We can answer this using the algebra of types.

Here, the two constructors are combined via a disjoint union, corresponding to the addition of types.
The constructor `Nil` takes no arguments and admits only a single value, mapped to $1$; `Cons a (List a)` pairs a value of type `a` with another list, yielding the product $a times List a$. Thus, we obtain the algebraic equation:

$
  List a cong 1 + a times List a,
$

where $cong$ denotes an *isomorphism of types*: there are functions in both directions whose composites are the identity functions. Such functions convert between the two representations without losing any information.

How do we solve this equation? Suppose we temporarily set aside type-theoretic interpretations and treat it as an ordinary polynomial equation. Letting $L$ represent $List a$, we rewrite it as:
$
  L = 1 + a times L.
$

Treating $L$ and $a$ as rational numbers, with $a != 1$, and applying standard algebra, we obtain the solution:
$
  L = 1/(1 - a).
$

But there is no division operation in algebraic data types!
How should we make sense of this result in terms of types? We can interpret $1/(1 - a)$ as a *formal power series*. A formal power series $sum_(n=0)^infinity c_n a^n$ is specified by its sequence of coefficients $(c_0, c_1, dots)$; $a$ is a symbol, and no numerical convergence is required. Addition is performed coefficient by coefficient. For series with coefficients $(c_i)_i$ and $(d_i)_i$, the coefficient of $a^n$ in their product is the finite sum $sum_(i=0)^n c_i d_(n-i)$. With integer coefficients, these operations define a ring of formal series. In this ring, multiplying the following series by $1-a$ gives $1$:
$
  L = 1 + a + a^2 + a^3 + dots.c.
$

We can validate this solution by substituting it back into the original equation:
$
  L & = 1 + a + a^2 + a^3 + dots \
    & = 1 + a times (1 + a + a^2 + dots) \
    & = 1 + a times L.
$

Having verified this series algebraically, what does it suggest for types? Here $a$ is a formal variable; it is not yet a type. Because the coefficients are nonnegative integers, the series suggests a candidate type expression: replace each power by a product of element types and the sum by a disjoint union. An identity of series alone does not prove a type isomorphism, nor does it select one solution of a recursive type equation. We will supply that structural argument using initial algebras.

Interpreting it term by term:

- $1$ corresponds to sequences of length 0, with `Nil` (the empty sequence) being the sole inhabitant;
- $a$ represents sequences of length 1;
- $a^2$, given by $a times a$, is the type of ordered pairs of elements of `a` and thus represents sequences of length 2;
- $a^3$, by the same logic, corresponds to sequences of length 3;
- and so forth.

Consequently, $1 + a + a^2 + dots.c$ represents precisely the sum of "all possible finite-length#footnote[
  We first interpret this declaration as an inductive type, whose values are built using finitely many constructor applications. Actual Haskell also permits infinite lists through lazy evaluation. We will give finite and infinite lists a common interpretation using final coalgebras later; partially defined values remain outside our model.
] sequences." In other words, any value of `List a` is either an empty sequence, or a sequence of length 1, length 2, and so on, forming an infinite sum type. The series describes these finite lengths explicitly. We will justify its interpretation as a recursive type below.

== Binary Trees and Catalan Numbers

This algebraic technique for solving type equations admits even richer and more intriguing applications. For instance, we can use it to determine how many distinct shapes a binary tree with $n$ elements can have.

In combinatorics, this quantity is given by the $n$-th Catalan number. Here left and right children are distinguished, and $n$ counts non-empty nodes. Letting $B_n$ denote the number of distinct shapes, we have $B_0=1$ for the empty tree and, for $n >= 1$, the recurrence relation $ B_n = sum_(i=0)^(n-1) B_i B_(n-1-i), $
which can be solved to produce the closed-form solution $ B_n = 1/(n+1) binom(2n, n). $

The recursive type declaration leads to the same counting equation. We can solve that equation by formal algebra, then justify its interpretation by decomposing finite trees into shapes and labels.

Let's define a binary tree in Haskell as

```haskell
data Tree a = Empty | Node a (Tree a) (Tree a)
```

This translates into the recursive algebraic data type equation
$
  Tree a cong 1 + a times Tree a times Tree a
$

and its corresponding algebraic equation, where $T$ represents $Tree a$,
$
  T = 1 + a T^2.
$

Just as we did when solving for `List a`, we seek a solution for $T$ in the form of a power series in $a$.
This time, however, the equation is quadratic in $T$, meaning that solving for $T$ directly and expanding the resulting radical can become cumbersome. Instead, we can apply the Lagrange inversion formula to extract the coefficients of the power series expansion of $T$ in terms of $a$ directly.

The formula we need is the following: if $U(a)=a phi(U(a))$ has zero constant coefficient, then, for $n >= 1$,
$
  [a^n] U(a) = 1/n [t^(n-1)] phi(t)^n.
$
Here $[x^n]f(x)$ denotes the coefficient of $x^n$ in a formal series $f(x)$, and $t$ is an independent formal variable. We use this formula over rational coefficients, with $phi(0) != 0$; the equation determines $U(a)$ recursively, one coefficient at a time.

Setting $U = T - 1$ gives $U=a(U+1)^2$, with zero constant coefficient. Taking $phi(t)=(t+1)^2$ therefore yields
$
  [a^n] U = 1/n [t^(n-1)] (t + 1)^(2n) = 1/n binom(2n, n-1) = 1/(n+1) binom(2n, n).
$

The binomial coefficient $binom(m,k)=m!/(k!(m-k)!)$ counts choices of $k$ positions from $m$, and is the coefficient of $t^k$ in $(1+t)^m$; $m!=1 times 2 times dots times m$, with $0!=1$.

That is, $ U = sum_(n = 1)^∞ 1/(n+1) binom(2n, n) a^n, $

and $ T & = U+1 = sum_(n = 0)^∞ 1/(n+1) binom(2n, n) a^n \
  & = 1 + a + 2a^2 + 5a^3 + 14a^4 + dots.c. $

The series suggests the following decomposition of the finite binary-tree type, which we will justify after constructing that type:
- $1$ corresponds to the empty tree;
- $a$ represents trees with 1 node;
- $2a^2$ accounts for trees with 2 nodes, exhibiting 2 distinct shapes;
- $5a^3$ accounts for trees with 3 nodes, exhibiting 5 distinct shapes;
- and so on.

Thus the candidate coefficient for trees with $n$ nodes is the $n$-th Catalan number:
$
  1/(n+1) binom(2n, n).
$

== Formal Parameters and Completion

When introducing recursive types in the opening section, we selected `List a` as our guiding example. But why not examine the even simpler natural number type? Let us give it a try.

Expressing the definition of natural numbers in Haskell

```haskell
data Nat = Zero | Succ Nat
```

as an algebraic equation yields
$
  N = 1 + N.
$

Interpreted in any number field, this equation clearly has no solution: subtracting $N$ from both sides leaves the contradiction $0 = 1$.
How can this be?
Does this imply that the natural number type is not a valid type?
Certainly not.
Rather, the flaw lies in how we are interpreting the equation.

To keep track of the number of `Succ` constructors, introduce a formal variable $a$ and consider
$
  N = 1 + a N.
$

The coefficient of $a^n$ counts the values constructed using exactly $n$ successors. This is the same formal equation we solved for `List a`, giving
$
  N = sum_(n = 0)^∞ a^n.
$

We now interpret each power $a^n$ as a singleton type, since there is exactly one natural number with $n$ successors. The resulting type expression is
$
  N = sum_(n = 0)^∞ 1 = 1 + 1 + 1 + dots.c.
$

This step changes the interpretation from formal series to types. It is not numerical evaluation at $a=1$, which is not defined for an arbitrary formal power series. The infinite sum of singleton types retains a separate tag $n$ for each summand, and therefore has one value for each natural number.

We still need to define such an infinite sum of types. A *completion* will enlarge our system so that these sums exist, while preserving the operations already used for non-recursive types. Formal series supplied the coefficients; the completion must supply actual types and their functions.

== A Categorical Completion of the Type Algebra

The algebraic system for non-recursive types is a *bicartesian closed category* (BiCCC): a category with finite products, finite coproducts, and exponentials. Its objects interpret types and its arrows interpret functions. The operations
$
  bold(0), quad bold(1), quad A+B, quad A times B, quad B^A
$
interpret the empty type, the unit type, the tagged sum type, the pair type, and the function type, respectively. Thus booleans are $bold(1)+bold(1)$, and boolean functions have type $(bold(1)+bold(1))^(bold(1)+bold(1))$. We write $n A$ for $n$ copies of $A$ in a sum, and $A^n$ for $n$ copies in a product, with $A^0=bold(1)$.

This makes finite type expressions precise, but does not supply the infinite sum needed for lists. For example, the category of finite sets is a BiCCC, yet an infinite sum of singleton types cannot be a finite set. The obstruction comes from the available types, rather than from numerical divergence.

One way to obtain the required infinite constructions while preserving the existing type operations is the following completion. It is not necessary to choose this particular construction if we already work in sets. For this construction, we also require the BiCCC $cal(C)$ to be *extensive*. The relevant meaning is that sum branches are disjoint, and a map into a sum determines a corresponding decomposition of its domain:
$
  f: X -> A+B
  quad "gives" quad X cong X_A+X_B.
$
The two pieces map to $A$ and $B$, respectively. In sets these are exactly the inputs sent to each branch. This allows a function to choose different branches for different inputs, while keeping that choice explicit#footnote[
  We assume $cal(C)$ is small, meaning that its objects and arrows form sets. The full definition of extensivity is given by Carboni, Lack, and Walters in #link("https://doi.org/10.1016/0022-4049(93)90035-R")[_Introduction to extensive and distributive categories_]. We only need the finite version here.
].

A standard completion first embeds the original types into a category of *presheaves*, then applies *sheafification*:
$
  cal(C) ->^y PSh(cal(C)) ->^a Sh(cal(C),J),
  quad cal(E):=Sh(cal(C),J).
$
Here a presheaf records values with a varying parameter object $X$. The embedding $y$ represents a type $A$ by its parameterized values, namely the maps $X -> A$.

The second step corrects how sums behave. A sum of presheaves initially asks the entire parameter object to choose one branch. But a map $X -> A+B$ may use both branches on the two pieces $X_A,X_B$. *Sheafification* allows values specified separately on pieces of a finite decomposition to combine into a value on the whole object, and identifies descriptions that agree on those pieces. The symbol $J$ specifies these finite decompositions, including the empty decomposition of $bold(0)$; $Sh(cal(C),J)$ is the category of assignments satisfying this gluing requirement, called *sheaves*#footnote[
  A general construction and its properties can be found in the Stacks Project, #link("https://stacks.math.columbia.edu/tag/00W1")[Sheafification]. The details of that construction are not needed for the type calculations below.
].

For this choice of $J$, the composite embedding $L=a compose y$ retains all maps between original types and preserves their finite sums, products, and function types. For example,
$
  L(A+B) cong L(A)+L(B),
  quad L(B^A) cong L(B)^(L(A)).
$
Here is why these preservation claims hold for this topology. A representable presheaf $y(B)$ is already a sheaf: maps from the pieces of a finite coproduct into $B$ glue uniquely to a map from the coproduct. Consequently $L(B)$ can be identified with $y(B)$, and the Yoneda lemma gives full faithfulness. Yoneda preserves products. For function types, the exponential in presheaves satisfies
$
  ((y(B))^(y(A)))(X)
  cong sans("Nat")(y(X) times y(A),y(B))
  cong cal(C)(X times A,B)
  cong cal(C)(X,B^A).
$
Here $sans("Nat")$ denotes natural transformations. This identifies the presheaf exponential with the representable sheaf $y(B^A)$; its universal property therefore also holds among sheaves.

For sums, extensivity says that every map $X -> A+B$ decomposes $X$ into the part mapping to $A$ and the part mapping to $B$. On that covering decomposition it is a section of one branch at a time. Disjointness ensures that these local descriptions identify exactly the same maps after gluing. Thus sheafifying the presheaf sum $y(A)+y(B)$ gives $y(A+B)$. The empty cover gives the corresponding statement for $bold(0)$. These arguments establish preservation for this embedding; they do not assert that sheafification preserves arbitrary exponentials.

The new category $cal(E)$ is again a BiCCC, and it supplies the infinite sums, chain colimits, and chain limits used below. This is the purpose of the completion: our existing type algebra continues to work, and its infinite constructions now denote actual objects.

To keep the remaining discussion concrete, we describe values and functions in sets. This is also the result of the completion when we begin with a small skeleton of finite sets: a sheaf $H$ is determined by the set $H(bold(1))$, since the decomposition of an $n$-element set into singletons forces $H(n) cong H(bold(1))^n$. The chain constructions below work in the general $cal(E)$ as well; the explicit disjoint-union representation by ordinary finite and infinite lists is a statement about sets.

== Finite Construction and Initial Algebras

Return to the list expression
$
  F(X)=bold(1)+A times X.
$
It acts on a function $h: X -> Y$ by retaining the constructor and element of $A$, and applying $h$ to the recursive argument. This makes $F$ a *functor*: the same expression acts consistently on both types and functions.

Starting with the empty type and repeatedly applying $F$ gives
$
  D_0=bold(0), quad D_(n+1)=F(D_n).
$
The first stages are
$
  bold(0) -> bold(1) -> bold(1)+A -> bold(1)+A+A^2 -> dots.c.
$
Products distribute over sums in a BiCCC, so
$
  D_n cong P_n:=sum_(0 <= k < n) A^k.
$
We take $P_0=bold(0)$. The stage $D_n$ contains exactly the lists of length less than $n$, and its map to $D_(n+1)$ keeps each existing list with the same length and elements.

Their *colimit* collects all stages, identifying each list with its unchanged copy in later stages:
$
  M:=colim_n F^n (bold(0))
  cong sum_(n=0)^infinity A^n.
$
The notation $F^n$ means $n$ successive applications of $F$. The colimit also specifies how to define functions from $M$: functions on the stages that agree on each shared list determine exactly one function on $M$.

This explains finite construction, but we can say more about recursion. An *$F$-algebra* is a type $B$ equipped with a function $b: F(B) -> B$. For lists it specifies a value for `Nil` and an operation that combines an element of $A$ with an already interpreted tail. The constructor function $alpha: F(M) -> M$ makes $M$ an algebra too. A function $h: M -> B$ respects these interpretations when
$
  h compose alpha=b compose F(h).
$
It first interprets a constructed list or, equivalently, interprets its tail and then applies the target operation.

The algebra $(M,alpha)$ is *initial* if every target algebra admits exactly one such function. We write $M=mu F$. For finite lists this function is the familiar fold:

```haskell
foldList :: b -> (a -> b -> b) -> List a -> b
foldList z step Nil = z
foldList z step (Cons x xs) = step x (foldList z step xs)
```

The arguments `z` and `step` specify the target algebra. The constructor equations determine the result on every finite list, by induction on its length. Choosing a step that adds one computes length; choosing `z = 0` and `step = (+)` computes the sum of an integer list.

Initiality is what selects finite construction from the equation $X cong F(X)$. For example, both the natural numbers and the natural numbers with an extra value $infinity$ can satisfy $X cong bold(1)+X$, with successor fixing $infinity$ in the latter. But no constructor-respecting function to the ordinary natural numbers can interpret that extra value: it would require $h(infinity)=h(infinity)+1$.

The same construction works for finite polynomial type expressions, including $bold(1)+A times X^2$ for binary trees. In our completion these functors preserve the colimits of the increasing chains in question, which gives the standard initial-algebra formula
$
  mu F cong colim_n F^n (bold(0)).
$
For trees the stages bound height, rather than node count: each iteration permits one further level of nodes. Every finite tree appears at a finite stage. Setting $A=bold(1)$ in the list construction gives the natural number type.

We can now justify the earlier tree series structurally. Let $sans("Shape")_n$ be the finite set of ordered binary-tree shapes with exactly $n$ non-empty nodes. Traverse each tree in preorder: visit the root, then the left subtree, then the right subtree. Erasing its labels gives a shape, and recording the labels in that order gives an element of $A^n$. Conversely, the shape and that ordered tuple uniquely reconstruct the labeled tree. These operations are inverse, so
$
  Tree A cong sum_(n=0)^infinity sans("Shape")_n times A^n.
$
The empty shape is unique. A non-empty shape with $n$ nodes consists of a root, a left shape with $i$ nodes, and a right shape with $n-1-i$ nodes, for a unique $i$. Hence the numbers $B_n=abs(sans("Shape")_n)$ satisfy
$
  B_0=1, quad B_n=sum_(i=0)^(n-1) B_i B_(n-1-i).
$
Their generating series therefore satisfies $T=1+a T^2$, which determines its coefficients recursively. The series found by Lagrange inversion has precisely these coefficients. This supplies both parts of the argument: the shape-and-label decomposition gives the type isomorphism, and formal algebra computes the number of shapes in each summand.

== Keeping the Remainder

For a real number $a$ with $abs(a)<1$, the geometric series converges to $1/(1-a)$. After its first $n$ terms, the exact identity is
$
  1/(1-a)=1+a+dots+a^(n-1)+a^n/(1-a).
$
The last term is the *remainder*. Its numerical value tends to zero as $n$ increases, which justifies the infinite sum in analysis. The identity also holds for formal power series, where no numerical convergence is involved.

Our type calculation used the finite powers $bold(1),A,A^2,dots$ to describe lists of each finite length. Infinite lists require us to examine what the remainder means for an individual value. Inspecting a list once either finds `Nil` or finds `Cons` with a first element and a tail. Inspecting the tail repeats the same choice. After two inspections, the possibilities are:

- the list ended immediately;
- it had one element, and then ended;
- it had two elements, followed by a tail that we have not yet inspected.

The third possibility includes both a two-element list and every longer list with that prefix. It also includes an infinite list with the same first two elements. The observations so far cannot distinguish them.

Writing $W$ for a type with the list unfolding $W cong bold(1)+A times W$, applying this unfolding twice gives
$
  W cong bold(1)+A times (bold(1)+A times W)
  cong bold(1)+A+A^2 times W.
$
The remainder $A^2 times W$ records the two elements already found together with their remaining tail. After $n$ inspections, this becomes
$
  W cong P_n+A^n times W,
  quad P_n=sum_(0 <= k < n) A^k.
$
The branches of $P_n$ describe lists whose end has already been found. The last branch records $n$ elements and a tail still to be inspected. More generally, for our list expression $F(X)=bold(1)+A times X$,
$
  F^n (X) cong P_n+A^n times X.
$

A finite list eventually leaves the remainder branch when we find its end. An infinite list stays in that branch at every finite depth. This distinction concerns each particular list: even among finite lists, the whole remainder is never empty at a fixed depth if $A$ has an element, because there are lists longer than any chosen bound.

For numerical series, convergence lets us discard a remainder whose value tends to zero. Here $A$ is a type, and inspecting more constructors does not make a remaining tail smaller in any numerical sense. To describe infinite lists, we must retain what each finite inspection tells us and require those observations to agree.

== A Limit of Finite Observations

A formal power series gives a familiar example of determining infinite data from finite information. For instance, the successive truncations of $1+2a+3a^2+dots$ are
$
  1, quad 1+2a, quad 1+2a+3a^2, quad dots.c.
$
Each truncation supplies one more coefficient. Discarding its new highest-degree term recovers the previous truncation. Conversely, any family of truncations that agrees in this way specifies exactly one coefficient at each degree, and hence one formal series.

We can describe a list by observations of increasing depth in the same way. An observation records the elements inspected so far and whether an end has been found. Write *open* for a prefix whose tail has not been inspected, and *ended* for a complete list whose end has been confirmed. For the finite list $[7,9]$, the observations at depths $0,1,2,3,dots$ are
$
  "open"(), quad "open"(7), quad "open"(7,9),
  quad "ended"(7,9), quad dots.c.
$
Depth $2$ has found two elements but has not examined their tail; depth $3$ discovers that this tail is empty. Every later observation records that same completed list. For the infinite sequence $7,9,11,dots$, the observations instead remain open:
$
  "open"(), quad "open"(7), quad "open"(7,9),
  quad "open"(7,9,11), quad dots.c.
$

At depth $n$, an observation either describes an ended list of length less than $n$, or gives exactly $n$ elements with the tail unexamined. Its type is therefore
$
  Q_n:=P_n+A^n cong F^n (bold(1)).
$
This follows from the remainder expression by replacing $X$ with $bold(1)$: there is just one marker for an unexamined tail, with no information about its contents. In particular, $Q_0=bold(1)$ records nothing, and $Q_1=bold(1)+A$ records either a confirmed empty list or one element with an unexamined tail. Although $Q_n$ has the same sum expression as the construction stage $D_(n+1)$, its last branch records a prefix rather than a confirmed complete list.

A deeper observation must agree with every shallower one. We compare them by discarding the last inspection. Already confirmed ends remain confirmed whenever they were visible at the shallower depth. But discarding the third inspection of $[7,9]$ loses its termination information:
$
  "ended"(7,9) -> "open"(7,9).
$
Discarding the second inspection also loses the second element:
$
  "open"(7,9) -> "open"(7).
$
These truncations define maps
$
  Q_0 <-^(q_0) Q_1 <-^(q_1) Q_2 <-^(q_2) dots.c.
$
Formally, $q_0$ is the unique map to $bold(1)$, and $q_(n+1)=F(q_n)$. A family $(x_n)_n$ of observations is *compatible* if truncating each observation gives its predecessor:
$
  x_n in Q_n,
  quad q_n (x_(n+1))=x_n
  quad "for every" n.
$

We now define a new object $T$ containing all compatible families. This need not recover the earlier $W$: finite lists already satisfy $W cong bold(1)+A times W$, but contain no infinite lists. The unfolding of any such $W$ gives observations and hence a map into $T$; the unfolding equation alone does not make that map an isomorphism.

In sets, each compatible family specifies a whole finite or infinite list. If some observation confirms an end, all later observations describe that same finite list. If no observation confirms an end, its prefixes supply one element at every natural-number position, giving an infinite sequence. Conversely, every finite or infinite list gives one such family. Thus the complete value is determined by all its mutually consistent finite observations.

This construction is called an *inverse limit*. In sets, it is the subset of the product consisting of compatible families:
$
  T:=lim_n Q_n
  =\{(x_n)_n in prod_n Q_n quad "|" quad q_n (x_(n+1))=x_n " for all " n\}.
$
The formal-series example has exactly this form. Over a coefficient ring $R$, the quotient $R[a]/lr((a^n))$ records the coefficients of degree less than $n$, and the truncation maps discard further coefficients. Consequently,
$
  R[[a]] cong lim_(n >= 1) R[a]/lr((a^n)).
$
The ring operations on these compatible families are computed coordinate by coordinate.

The categorical definition of a limit captures this same determination by observations: a compatible family of maps into the stages determines exactly one map into their limit. For our list observations, the concrete description in sets is
$
  T cong A^*+A^NN,
  quad A^*:=sum_(n in NN) A^n,
  quad A^NN:=prod_(n in NN) A.
$
Here $A^*$ is the set of finite lists, with each length recorded by a separate sum branch. The countable product $A^NN$ is the set of infinite sequences $(a_0,a_1,a_2,dots)$, equivalently functions from the natural numbers to $A$.

The infinite part is not an additional term in the original formal power series, whose degrees are all finite. It arises from retaining the remainder at every depth and allowing a compatible family whose end is never confirmed.

== Final Coalgebras and Infinite Lists

There is a familiar programming way to specify an infinite list without writing all of its elements:

```haskell
countFrom :: Integer -> [Integer]
countFrom n = n : countFrom (n + 1)
```

For any starting number, this rule determines the next element and how to continue. Lazy evaluation allows us to request a finite prefix: `countFrom 7` gives $7,8,9,dots$, and producing its first three elements requires only three applications of the rule.

A similar rule can produce a finite list. Starting from a natural number $k$, report an end if $k=0$; otherwise return $k$ and continue from $k-1$. Starting from $3$ produces $[3,2,1]$. Both examples work by making one decision at a time: either end, or supply an element together with the information needed for the next decision. We call that information the *state*; in these examples it is the current number.

For an arbitrary state type `s`, this rule has Haskell type `s -> Maybe (a, s)`. Its two results are `Nothing` for termination and `Just (x, s')` for an element and the next state. We can use the same unfolding function for every such rule:

```haskell
unfoldList :: (s -> Maybe (a, s)) -> s -> [a]
unfoldList next s =
  case next s of
    Nothing -> []
    Just (x, s') -> x : unfoldList next s'
```

For example, choosing `next n = Just (n, n + 1)` gives the behavior of `countFrom`. If each call to `next` finishes after finitely many computation steps, so does each requested finite prefix. This is *productivity*: it permits observing an infinite list without computing all of it at once. Partially defined Haskell values remain outside our model.

A one-step rule determines a unique whole list because repeating it fixes every finite observation, and stopping an observation early gives exactly the observation at a shallower depth. These observations are compatible, so the limit just constructed supplies a unique value of $T$. The value is finite if the rule eventually reports an end, and infinite if it continues at every step.

Compare this with the earlier `foldList`. A fold takes an existing finite list and interprets its constructors: `z` gives the result for `Nil`, and `step` combines the first element with the result already obtained for the tail. An unfold starts with a state and chooses the next constructor: either end the list, or give an element and a next state. Thus a fold turns constructed data into a result, while an unfold turns a rule and a starting state into observable data. Folds on finite lists are determined by induction on length; unfoldings are determined by their observations at every finite depth.

We can now make this property precise. The one-step rule is a function
$
  c: S -> bold(1)+A times S=F(S).
$
A type $S$ equipped with such a function is called an *$F$-coalgebra*. The list type $T$ also has a one-step observation function
$
  sans("out"): T -> bold(1)+A times T.
$
It reports termination for the empty list; otherwise it returns the first element and the remaining finite or infinite list. Reattaching the element, or forming the empty list, reverses this observation, so $sans("out")$ is an isomorphism.

The unfolding function $h: S -> T$ must preserve the rule's next decision. For each state $s$, if $c(s)$ reports termination, $h(s)$ must be the empty list. If $c(s)$ gives $(a,s')$, then $h(s)$ must have first element $a$ and tail $h(s')$. These requirements are expressed by
$
  sans("out") compose h=F(h) compose c.
$
There is exactly one such $h$ for every coalgebra $(S,c)$. This is the defining property of a *final coalgebra*, and we write $T=nu F$. The term *final* refers to the direction of these functions: every coalgebra has a unique observation-preserving map into this one.

For comparison, the initial algebra $M=mu F$ has constructors $alpha: F(M) -> M$. An algebra $b: F(B) -> B$ specifies how to interpret those constructors, and initiality gives a unique function $f: M -> B$ carrying out that interpretation. The two properties can be set side by side:

#table(
  columns: (auto, 1fr, 1fr),
  align: (left, left, left),
  inset: 0.5em,
  table.header([], [*Initial algebra*], [*Final coalgebra*]),
  [One-step rule], [$b: F(B) -> B$], [$c: S -> F(S)$],
  [List values in sets], [$M=A^*$], [$T=A^*+A^NN$],
  [Unique function], [$f: M -> B$ (fold)], [$h: S -> T$ (unfold)],
  [Required equation], [$f compose alpha=b compose F(f)$], [$sans("out") compose h=F(h) compose c$],
)

The direction of each rule matches its purpose: an algebra combines an element with an interpreted tail, and a coalgebra exposes an element with a next state. Initiality determines functions from finite constructed lists; finality determines functions into complete finite or infinite behaviors.

The limit description verifies finality directly. The rule $c$ gives finite-observation maps $o_n: S -> Q_n$ by
$
  o_0=!_S,
  quad o_(n+1)=F(o_n) compose c,
$
where $!_S$ forgets the state by mapping it to $bold(1)$. Their truncations agree, so they determine one map into $T$. Its head and tail follow the rule by construction. Any other map respecting that rule has the same observations at every depth, hence is equal to it.

In categorical notation, this gives the final-coalgebra formula
$
  nu F cong lim_n F^n (bold(1)).
$
For the list functor this construction also works in our completion#footnote[
  The construction requires $F$ to preserve the indicated limit; this holds for $F(X)=bold(1)+A times X$ in our completion. The sequence of observations, with the truncation maps above, is called its _final chain_. See Bart Jacobs, #link("https://www.cs.ru.nl/B.Jacobs/CLG/JacobsCoalgebraIntro.pdf")[_Introduction to Coalgebra: Towards Mathematics of States and Observation_], Sections 1.2 and 4.6.
]. Its explicit representation in sets is
$
  nu X.(bold(1)+A times X) cong A^*+A^NN.
$
For $A=bold(1)$, the elements carry no information beyond termination, giving one value for every finite length and one that never ends: $NN+\{infinity\}$. For $A=bold(0)$, there are no elements to return, so only the empty list remains. An infinite list also explains why the earlier length fold cannot always return a natural number: it never reaches the base case.

If a rule always supplies another element, it produces an infinite sequence, also called a *stream*. Such a sequence is determined by its prefixes, with one coordinate for each natural number. Removing the termination branch gives $G(X)=A times X$, and the same construction yields
$
  nu G cong lim_n A^n cong prod_(n in NN) A=A^NN.
$
Its observation function returns the first coordinate and the remaining sequence. With no termination constructor there are no finite constructed values, so $mu G=bold(0)$.

Both forms of recursion use $F^n (X) cong P_n+A^n times X$. Taking $X=bold(0)$ retains the completed finite lists, and collecting the increasing construction stages gives the initial algebra. Taking $X=bold(1)$ records finite observations with an unexamined tail, and requiring those observations to agree gives the final coalgebra. The latter includes lists that have an end and sequences whose every finite prefix can be observed without ever reaching one.
