#import "/templates/post.typ": post
#show: post.with(
  title: "What Makes PEG Unparsing Difficult?",
  pubDate: datetime(year: 2026, month: 12, day: 3),
  // draft: true,
)

= What Makes PEG Unparsing Difficult?

Suppose we want to turn an abstract syntax tree (AST) representing an arithmetic expression back into text. The easiest approach is probably to put a pair of parentheses around every binary operation, producing something like

```text
((a + (b * c)) + d)
```

although most of us would prefer to read

```text
a + b * c + d
```

The latter representation contains less explicit information about the structure of the expression, yet we can recover exactly the same AST from it. This is possible because both the parser and the reader know something about operator precedence and associativity. A good unparser makes use of this shared knowledge rather than spelling out every detail of the structure it represents. When implementing such an unparser, however, we typically find ourselves describing operator precedence once again, even though we have already encoded it in the grammar. Why do we have to teach the unparser something that the parser already knows?#footnote[
  I use _unparsing_ for the construction of a textual representation of a semantic value, and _pretty printing_, in the narrower sense, for arranging that representation visually. The placement of parentheses is primarily an unparsing problem; the placement of line breaks is primarily a pretty-printing problem.
]

I have been exploring this question in the context of Parsing Expression Grammars (PEGs)@fordParsingExpressionGrammars2004. It turns out that the difficulty of generating an unparser from a PEG has an interesting connection to a problem that programming language researchers have been dealing with for decades: program verification.

== When Composition Fails

Let us first clarify what we want from an unparser. Given a parser of type `String → Option AST`, we would like to obtain an unparser of type `AST → String` satisfying

$
  op("parse")(op("unparse")(italic("ast"))) = op("some")(italic("ast"))
$

for every AST that we intend to support. We do not require the opposite round trip to recover the original text: the parser may have discarded whitespace, redundant parentheses, and other details that are absent from the AST. In fact, this loss of information is rather useful. It gives the unparser the freedom to choose between different representations of the same value.#footnote[
  Mathematically, an unparser is a right inverse of the parser on its supported domain.
  Finding the left inverse, which would recover the original source code, is a different problem, requiring additional information or a different representation of the parsed value.
]

One might hope that if a parser is implemented using parser combinators, the corresponding unparser could be obtained by reversing each of the combinators. For example, given two parsers `p` and `q`, we can construct a parser that runs them sequentially and returns a pair of values. The corresponding unparser would simply concatenate the representations produced by the individual unparsers:

```haskell
unparsePair (a, b) = unparseP a ++ unparseQ b
```

Unfortunately, this approach does not work in general for PEGs. A PEG describes a language in terms of how its strings are recognized, rather than how they are generated. In particular, its choice operator `/` tries the alternatives in order, committing to the first one that succeeds.#footnote[
  In a PEG, the success of an alternative commits the choice even if a subsequent expression fails. This differs from treating alternatives as nondeterministic productions in a generative grammar like LL or LR.
] Consider the following grammar, where `=>` specifies the value returned by each alternative:

```text
P ← "ab" => X
  / "cd" => X
  / "a"  => A
  / "c"  => C

Q ← "b" => Z
  / "d" => Z

S ← P Q EOF
```

Viewed in isolation, `P` has a perfectly reasonable unparser that produces `a` for `A` and `c` for `C`. Similarly, an unparser for `Q` can produce either `b` or `d` for `Z`. The trouble begins when we put them together. If we want to represent `(A, Z)`, choosing `b` produces the string `ab`, which causes `P` to take its first alternative, consuming the entire input and leaving nothing for `Q`. Choosing `d`, on the other hand, produces `ad`, which is parsed exactly as intended. For `(C, Z)`, the situation is reversed.

#table(
  columns: (1fr, 1fr, 1fr),
  inset: 0.5em,
  [AST], [`unparse Z = b`], [`unparse Z = d`],
  [`(A, Z)`], [`ab` ✗ (`parse "ab" = X`)], [`ad` ✓],
  [`(C, Z)`], [`cb` ✓], [`cd` ✗ (`parse "cd" = X`)],
)

Neither representation of `Z` is inherently wrong, yet neither can be chosen independently of the surrounding construction. Reversing the order of computation does not help: even if we construct `Q` before `P`, the unparser for `Q` still needs to know something about what `P` is supposed to produce. The compositionality of parsing does not translate directly into the compositionality of unparsing.

This example illustrates a peculiar consequence of the recognition-oriented nature of PEGs. In the parser, ordered choice determines how a given string is interpreted. In the unparser, it determines which representations can be used together. A similar phenomenon occurs with greedy repetition: generating the desired number of elements is insufficient unless the parser also stops repeating at the intended position. Syntactic predicates are an even more striking example, since they consume no characters at all but nevertheless impose requirements on the characters produced by their surroundings. What appears as control flow in a parser becomes a collection of constraints in its inverse.

== What Can We Automate?

The difficulty illustrated above is not merely a matter of finding a clever enough algorithm. Ford's original paper on PEGs establishes that it is undecidable whether an arbitrary PEG recognizes a nonempty language. Imagine attaching a trivial semantic action to such a grammar, returning the same value `()` for every successful parse. The problem of determining whether `()` has a textual representation is now precisely the problem of determining whether the grammar recognizes anything at all.#footnote[
  Ford proves the undecidability of PEG emptiness in §3.4 of his paper. To obtain a full-input parser from a PEG expression `G`, one can use `&G .* EOF`, testing whether `G` succeeds and then consuming the entire input. The reduction does not depend on complicated semantic actions. Nor does it rule out enumerating strings to find a representation of a value already known to be in the parser's range, assuming terminating recognition and decidable equality.
] In other words, even deciding whether a particular value can be unparsed is undecidable in general.

Undecidability does not, however, tell us very much about how useful an automated tool can be. There is a familiar example of this in programming languages: the general problem of verifying a program against a specification is undecidable, yet we have developed remarkably effective tools for program verification. One of the ideas that makes this possible is _verification condition generation_ (VCG). Rather than attempting to decide whether a program is correct in one step, a verifier makes use of the structure of the program to derive logical conditions that are sufficient for its correctness. Some of these conditions can be discharged automatically; others require additional knowledge from the programmer. The important observation is that the process of generating the conditions can be separated from the process of solving them.

Could we adopt a similar attitude towards unparsing? Instead of asking whether a grammar contains enough information to generate an entire unparser automatically, we might ask how much of the unparser can be generated from that information, and what remains to be supplied by the programmer. There is already an interesting precedent for this approach in François Pottier's _Correct, Fast LR(1) Unparsing_@pottierCorrectFastLRUnparsing2024.

Pottier's approach divides the construction of a concrete syntax tree into two steps. The programmer first translates the AST into a tree containing alternative representations, such as an expression with or without surrounding parentheses. This intermediate structure is called a _disjunctive concrete syntax tree_ (DCST). A separate algorithm, called _settlement_, resolves these alternatives using the behavior of the LR parser. The programmer describes possible representations; the algorithm is responsible for choosing a compatible concrete syntax tree from among them.
// #footnote[
//   See the distinction between _describe_ and _settle_ in Pottier's paper. The paper provides a correctness guarantee for settlement and discusses both a complete settlement algorithm and a faster, incomplete alternative. End-to-end correctness also depends on the user-supplied transformations.
// ]

What I find particularly interesting about this work is that it demonstrates the usefulness of automating only part of the unparsing process. It does not attempt to invert arbitrary semantic actions, nor does it require the programmer to implement every recognition-dependent decision by hand. Instead, it establishes a boundary between the two kinds of knowledge: knowledge about how semantic values may be represented, and knowledge about how those representations will be interpreted by the parser.

These two observations, one from program verification and the other from LR unparsing, suggest a way to think about the general PEG unparsing problem. Perhaps we can exploit the structure of a PEG to generate not necessarily a complete unparser, but an incomplete one whose missing pieces are accompanied by precise descriptions of what they need to accomplish.

== From Verification to Construction

To understand what those descriptions might look like, let us briefly recall how conditions arise in program verification. Suppose we want to verify a sequential composition of two programs, `C1; C2`, against a postcondition `K`. Instead of considering their combined behavior directly, we can ask what must hold between the two programs for the execution of `C2` to establish `K`, and then ask what must hold before `C1` to establish that intermediate condition. This is the familiar composition law for weakest preconditions@dijkstraGuardedCommands1975:
// #footnote[
//   Practical verification condition generators may require annotations such as loop invariants and procedure specifications. Their value lies in systematically generating proof obligations rather than deciding arbitrary program correctness.
// ]

$
  op("wp")(C_1; C_2, K) = op("wp")(C_1, op("wp")(C_2, K)).
$

The structure of the program tells us how to propagate the requirements of its specification. There is no need to invent a separate verification method for every possible sequential program: the same compositional rule tells us how to break the problem down.

Now recall our attempt to construct an unparser for `P Q`. Suppose we want to produce the pair `(a, b)`. If the unparser for `Q` produces some string `v`, then we need to be able to find a string `u` such that the parser for `P`, when given $u plus.double v$, produces `a` and leaves exactly `v` unconsumed. We can express this requirement as a condition on the output of `Q`:

$
  exists u. op("parseP")(u plus.double v) = (a, v).
$

Here, the second component of the parser's result denotes its remaining input. Notice the role of this condition. It is not a specification of `Q` considered in isolation, but a requirement imposed on its construction by another component. For our earlier example, this condition excludes `b` when we want to produce `(A, Z)` and excludes `d` when we want to produce `(C, Z)`. The apparent loss of compositionality arose because we were attempting to construct each component without accounting for the conditions induced by the others.

There is a precise mathematical correspondence between this kind of reasoning and weakest-precondition reasoning. In verification, a condition typically describes what must be true to guarantee a desired outcome; in construction, a condition describes what must be true for a desired outcome to be achievable. The former is concerned with guarantees about execution, whereas the latter is concerned with the existence of a suitable choice. Both kinds of conditions can be propagated compositionally@backRefinementCalculus1998#footnote[
  More formally, if a relation $R$ describes the possible results of a computation, its existential predicate transformer is defined by $diamond.stroked_R (K)(x) = exists y. R(x, y) and K(y)$. It satisfies the composition law $diamond.stroked_(R; T)(K) = diamond.stroked_R (diamond.stroked_T (K))$. This is the angelic interpretation of nondeterminism in the refinement calculus.
].
// Von Wright studied how to use angelic nondeterminism for program inversion@vonWrightProgramInversion1991.

This leads me to introduce a term of my own: _construction condition generation_ (CCG), deliberately named after verification condition generation. The idea is to exploit the structure of a parser to derive the conditions under which its inverse can be constructed, much as a VCG exploits the structure of a program to derive the conditions under which it is correct.

Such conditions need not always be complicated. Consider, for example, a small scannerless PEG:

```text
S     ← Id WS Token EOF
Id    ← [a-z]+
WS    ← " "*
Token ← ":" / Id
```

The whitespace between the two tokens is discarded from the semantic result. If we want to construct an identifier followed by a colon, `foo:` is perfectly acceptable. If we want to construct two identifiers, `foo` and `bar`, we need to produce `foo bar` rather than `foobar`, since the greedy repetition in `Id` would otherwise consume both identifiers. The requirement imposed by the first identifier on the remaining text is particularly simple: it must not begin with a letter. This is all the unparser needs to know to determine when a space is necessary.

Something similar happens with operator precedence. The various precedence levels in a handwritten unparser describe requirements that a subexpression must satisfy before it can be embedded into a larger expression without additional parentheses. Lexical boundaries and precedence levels, which initially appear to be unrelated mechanisms, can both be understood as manifestations of the conditions imposed by the grammar on local constructions. What we ordinarily implement by hand may be knowledge that we could have derived from the parser in the first place.

== A Subtle Difference

The analogy between VCG and CCG becomes particularly interesting when expressed in a dependently typed language. Suppose we have already implemented an unparser and would like to verify it. In Lean, its correctness can be expressed as a theorem of the following type:

```lean
theorem unparse_correct :
    ∀ a : AST, parse (unparse a) = some a := by
  ...
```

A verification condition generator can be viewed as a mechanism for decomposing the proof of such a theorem into smaller proof obligations. The program `unparse` is already given; what remains to be constructed is evidence of its correctness.

But suppose we do not yet have an unparser. What we want to construct is instead something of the following type:

```lean
def unparse (a : AST) :
    { s : String // parse s = some a } := by
  ...
```

This type describes a function that produces a string together with a proof that parsing the string yields the desired AST. At first sight, the difference between these two formulations seems rather insignificant. Under the Curry–Howard correspondence, both programs and proofs are terms inhabiting types, and in both examples the task of filling in the missing definition can be understood as a problem of type inhabitation.

There is, nevertheless, an important computational difference. In the first example, the missing term is a proof. Filling it in does not change how the unparser computes its result. In the second example, part of the missing term is the string itself, or, more precisely, the computation that produces it from the AST. Filling in this part determines the behavior of the resulting unparser. In a system such as Lean, proofs can be erased during compilation, whereas the computational part of the construction must remain.#footnote[
  In Lean, a subtype such as `{s : String // parse s = some a}` contains a computationally relevant value and a proof. This differs from the proposition `∃ s : String, parse s = some a`, whose proof does not in general give us an executable witness through elimination into computational types. Both examples assume that `AST` denotes the domain we intend to support.
]

A CCG would therefore have to deal with two kinds of unfinished work. It may need to generate obligations asking the programmer to establish that a proposed construction is correct, but it may also need to generate obligations asking the programmer to provide the construction itself. These obligations can depend on one another: the required proof may refer to a function that has not yet been implemented, and the type of that function may describe conditions imposed by other components of the unparser. This is more than a verification problem. The structure of the program being verified is itself part of what needs to be discovered. Fiat is a particularly relevant example of deductive synthesis in a proof assistant@delawareFiatDeductiveSynthesis2015.
// #footnote[
//   There is substantial prior work on deriving executable programs through constructive specifications and refinement. The term _construction condition generation_, as used here, is my own terminology for studying the extraction of construction tasks from the recognition structure of a grammar, rather than a claim that program inversion or deductive synthesis is new.
// ]

The distinction also clarifies what a successful CCG would achieve. Generating the condition that a suitable string must exist is easy; we already know how to write that condition. What would be useful is to exploit the grammar to generate part of the computation that produces the string, together with precise requirements on the parts that we cannot generate. Just as a useful VCG does more than restate the semantics of a program as a logical formula, a useful CCG would have to reveal some of the computational structure hidden inside an inverse specification.

This brings us back to the question about parentheses with which we started. When writing an unparser by hand, we already perform a form of this reasoning: we examine how the parser distinguishes expressions, derive the conditions under which particular representations are admissible, and implement a procedure that satisfies those conditions. The difficulty is that much of this reasoning remains implicit, scattered throughout the implementation of the unparser.

A parser is a program for recovering structure from text. Its structure may also tell us a great deal about how to construct that text, even when the construction cannot be derived entirely automatically. Whether we can make that knowledge explicit, in much the same way that a VCG makes the logical consequences of program structure explicit, remains an open question.

#bibliography("references.bib")
