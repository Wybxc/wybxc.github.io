#import "/templates/post.typ": post
#import "/components/web.typ": *
#show: post.with(
  title: "Let's Play Quine!",
  pubDate: datetime(year: 2026, month: 8, day: 26),
  draft: true,
)

= Let's Play Quine!

How can one write a program whose output is exactly its own source code?

This question was posed by Douglas Hofstadter in _Gödel, Escher, Bach_, where he coined the term "quine" for such a program#footnote[
  The term "quine" is named after the philosopher Willard Van Orman Quine. In the mid-twentieth century, he formulated a well-known self-referential paradox:
  "Yields falsehood when preceded by its quotation" yields falsehood when preceded by its quotation.
].

The most obvious approach is a program that reads its own source file and prints it. In Python, this can be written as:

```python
from pathlib import Path

print(Path(__file__).read_text(), end='')
```

But anyone with even a passing familiarity with quines will immediately object: "Reading your own source violates the rules!" They will then present a proper quine:

```python
s = 's = {!r}\nprint(s.format(s))'
print(s.format(s))
```

Here and below, the Python quine source ends with exactly one newline. This is quite a clever solution, but why is reading the source file disallowed? And where does the apparently magical pattern in the proper solution come from? To answer either question, we first need to say precisely what a quine is.

== A Weak Objection

A common objection to source-reading quines is that they are not robust. They assume that the source file remains accessible when the program runs. If the program is compiled into a binary and moved elsewhere, it may no longer be able to find that file.

However, this objection is not decisive. A program might read its source at compile time rather than at runtime. Rust's `include_str!` macro, for example, reads a text file during compilation and embeds the result into the executable:

```rust
fn main() {
    let s = include_str!(concat!(env!("CARGO_MANIFEST_DIR"), "/", file!()));
    print!("{s}");
}
```

Once compiled, this executable can print the embedded source even after the original file has been deleted.
Thus, dismissing the previous program solely on grounds of robustness is not entirely justified. We need a more precise criterion to distinguish it from a standard quine.

== The Semantics of Quines

"A program whose output is exactly its own source code" leaves several choices open. We must specify the source representation, the observable behavior, and which ways of obtaining source text the rules permit. These choices are part of the definition; robustness alone cannot settle them.

We use exact source strings, including whitespace and the final newline, with a fixed text encoding and no newline conversion. We fix a deterministic language semantics and a standard initial state $sigma_0$, with empty output and no program-specific data supplied through arguments, environment variables, or preloaded memory. Literal constants written in the program are allowed: executing an assignment may copy such a constant into memory.

To cover the Rust example, execution includes any compilation or macro expansion requested by the submitted source, followed by running the result. The fixed compiler and runtime are part of the execution model. Receiving and parsing the submitted source is the ordinary starting point of execution. A request by the program to read a file during compilation, however, is an observable read, just as a runtime file read is. We also mark any primitive that exposes the executing program's source as a *source-reflection effect*, even if its implementation consults memory rather than a file. Ordinary operations on explicit string literals do not have this effect.

These conventions distinguish processing code from providing that code to the program as data. They are explicit rules of the quine problem. They cannot be deduced merely from where an implementation stores its source.

We can express these rules using small-step operational semantics. A configuration is a pair $(p,sigma)$, where $p$ is the residual program or compilation task and $sigma$ is the machine state. The state records internal memory and the external resources that execution may observe or change. A transition
$
  (p,sigma) ->^alpha (p',sigma')
$
performs one step. Its label $alpha$ records the observable effect: $sans("Print")(s)$ emits the exact text $s$, $sans("Read")(f)$ reads a file, and $sans("Reflect")$ exposes the program's source. Other interactions have their own labels. An internal computation has label $epsilon$. For example, Python's `print(s)` emits the contents of `s` followed by a newline; that newline is part of the output.

A closed program with exact source string $p_0$ is a *quine* when its execution from $sigma_0$ reaches a normal successful termination after finitely many steps,
$
  (p_0,sigma_0) ->^(alpha_1) dots.h ->^(alpha_n) (p_n,sigma_n),
$
and every non-empty effect is text output whose concatenation is exactly $p_0$. A stuck or failed configuration does not count as successful termination. We restrict the discussion below to deterministic semantics#footnote[
  For a nondeterministic language, a corresponding definition would require every maximal execution to terminate successfully with only text output equal to the source. One would then use sets of behaviors rather than the single behavior used below.
].

This definition excludes both examples that obtain their source from a file. The Python program produces a runtime $sans("Read")$ effect. The Rust program produces one during macro expansion, even though its executable subsequently needs no file. A source-reflection primitive is excluded by the same rule. If we observed only the already compiled executable, we would lose the evidence needed to distinguish the Rust example; this is why the definition includes compilation.

== Why do Quines Exist?

The definition appears to demand circularity: the output must be the source of the very program producing it. But writing a recursive call does not by itself construct that source. A function returning its own definition, an expression evaluating to its own text, and a complete program printing its source are different specifications. We will work directly with the last one.

Let $sans("Src")$ be the set of exact source strings of closed programs in the fixed language. For $p in sans("Src")$, define
$
  ⟦p⟧ = bold(alpha)
$
when execution from $sigma_0$ terminates successfully and $bold(alpha)$ is its sequence of non-empty effects. We discard $epsilon$ steps. If execution diverges or fails, set $⟦p⟧=bot$. This deliberately forgets effects produced by unsuccessful executions; our proof will establish successful termination, so we will only need the complete effect trace in that case.

Write $p approx r$ when $⟦p⟧=⟦r⟧$. Thus two successfully terminating programs are equivalent only if their observable effect sequences agree, including reads and reflection. They may take different numbers of internal steps. Equality of their printed text alone would be too weak for the quine rule.

Let $sans("out")$ concatenate the text-output effects, and set $sans("out")(bot)=bot$. A quine satisfies
$
  sans("out")(⟦p⟧)=p.
$
This is a fixed-point equation for the partial map that runs a source string and extracts its output. The equation alone does not exclude other effects; we retain that part of the definition too.

Kleene's second recursion theorem gives a way to obtain such a program indirectly. Its fixed points are *behavioral*: for a suitable effective source transformation $F$, it constructs a program $q$ with $q approx F(q)$. It does not generally give the literal source equality $q=F(q)$. We will state explicit sufficient conditions for the construction and then choose $F$ so that its behavioral fixed point prints its own source.

== Kleene's Recursion Theorem

The ability to compute arbitrary functions is only one ingredient. We also need an effective way to represent code, insert constants into source, and execute the resulting code with the intended observable behavior. Rather than abbreviating these requirements as "Turing-complete and self-hosting," we will describe the operations used in the proof#footnote[
  Classical presentations use an acceptable numbering of programs, with a universal program and effective specialization. For the relation between such presentations and staged program construction, see #link("https://okmij.org/ftp/Computation/Kleene.pdf")[_Kleene Second Recursion Theorem: A Functional Pearl_]. The assumptions below give one sufficient implementation route; an internal evaluator is not claimed to be necessary for every quine construction.
].

A *template* $T in sans("Tpl")$ is a source string with one distinguished slot for a string literal. Its exact serialization $sans("quote")(T)$ records both the text and the slot position. Define the computable operations
$
  sans("quote"): sans("Tpl") -> sans("Code"), \
  sans("plug"): sans("Tpl") times sans("Code") -> sans("Src"),
$
where $sans("Code")$ consists of these string representations, and $sans("plug")$ inserts its second argument as a properly escaped literal. Templates are chosen so that each such insertion produces a closed program. For example, a template can be represented by the text before and after its slot, together with a fixed serialization of that pair.

The *diagonal* source construction is
$
  sans("diag")(T)=sans("plug")(T,sans("quote")(T)).
$
It inserts a representation of the template into the template's slot. The inserted object is string data, not a recursive reference to an unfinished program.

For the construction below, assume that the language supports the following facilities:

+ Exact finite strings, effective serialization and escaping, and pure implementations of the operations just described. In particular, a routine `diagonalize(c)` decodes a serialized template and returns the source obtained by plugging that same serialization into its slot.
+ A uniform way to turn an algorithm for a total computable transformation $F: sans("Src") -> sans("Src")$ into pure program code computing $F$ on strings. "Uniform" means that this translation is itself an algorithm on descriptions of algorithms. The resulting computation terminates on valid source strings and produces no observable effects.
+ A universal execution routine `run(s)` that executes the source string `s` in a fresh simulated standard state. Its bookkeeping uses only internal steps; it forwards the simulated program's observable effects and preserves successful termination. It also preserves the distinction between ordinary computation and the file-reading or source-reflection operations excluded above. The implementation is included in the generated program or supplied as fixed language machinery, so it introduces no additional file reads.

These are sufficient conditions on the chosen programming system, not consequences of the word "self-hosting." A compiler written in its own language does not by itself specify these string operations or this effect-preserving evaluator. Conversely, the proof does not require a language-provided `eval`: an implemented interpreter with the stated properties suffices.

Given an algorithm for $F$, we can now effectively build a template $D_F$. Its generated program first computes `diagonalize(c)` from the literal in its slot, then computes $F$ of that source, and finally runs the result. All helper implementations and the code computing $F$ are included in the template as needed. For every template $T$, the resulting behavior is
$
  ⟦sans("plug")(D_F,sans("quote")(T))⟧
  = ⟦F(sans("diag")(T))⟧.
$
Indeed, the inserted literal has value $sans("quote")(T)$, so diagonalization returns $sans("diag")(T)$. The first two computations terminate without effects, and the universal execution routine preserves the subsequent behavior. This derives the template property from the stated facilities instead of assuming the desired template already exists.

Now construct the closed source string
$
  q=sans("diag")(D_F)
   =sans("plug")(D_F,sans("quote")(D_F)).
$
Applying the preceding equation with $T=D_F$ gives
$
  ⟦q⟧
  &=⟦sans("plug")(D_F,sans("quote")(D_F))⟧ \
  &=⟦F(sans("diag")(D_F))⟧ \
  &=⟦F(q)⟧.
$
Hence $q approx F(q)$: we have obtained the behavioral fixed point. Moreover, the construction is effective. Starting from an algorithm for $F$, we generate $D_F$, serialize it, and fill its slot. We do not have to execute $F(q)$ to construct $q$.

== Quines as an Instance

We need one further operation: for each finite string $x$, effectively construct a closed program $sans("emit")(x)$ that terminates successfully and outputs exactly $x$, with no other effects. This is done by putting an escaped literal into a text-output statement. The output operation must not append an unintended newline; for example, Python's `print(literal, end='')` can be used here.

Choose the total source transformation
$
  F(p)=sans("emit")(p).
$
The construction above gives $q approx sans("emit")(q)$. Since $sans("emit")(q)$ terminates with only text output, so does $q$, and
$
  sans("out")(⟦q⟧)
  =sans("out")(⟦sans("emit")(q)⟧)
  =q.
$
Thus $q$ satisfies both parts of the quine definition: exact output and absence of other effects. Preserving the full successful effect trace is what licenses the second conclusion.

The two fixed-point statements now fit together. The recursion theorem gives the behavioral equation $q approx F(q)$. Choosing the source transformation $F(p)=sans("emit")(p)$ turns it into the source-output equation $sans("out")(⟦q⟧)=q$.

== From the Proof to a Quine Trick

The construction has two stages. Before execution, a generator builds a template and plugs its serialized representation into the slot:

```text
fixed_point(algorithm_for_F):
    D_F = build_template(algorithm_for_F)
    return plug(D_F, quote(D_F))
```

The program described by `D_F` has the following runtime body, with helper implementations included where necessary:

```text
c = □
q = diagonalize(c)
s = compute_F(q)
run(s)
```

The slot is replaced by a string literal before the program runs. The assignments, diagonalization, computation of $F$, and execution of its result happen at runtime. There is no runtime input supplying the source: the literal contains the template's representation, from which the program reconstructs its complete source by computation.

For $F=sans("emit")$, a general evaluator is unnecessary in the final program. Running the program generated by `emit(q)` simply writes `q`, so the runtime body can directly output the reconstructed string. This is the pattern in the Python example:

```python
s = 's = {!r}\nprint(s.format(s))'
print(s.format(s))
```

Let $T$ be the value assigned to `s`, and let $N$ be the one-character newline string. With exactly the spelling shown and one final newline in the source file, the complete source is
$
  q=T."format"(T) dot N,
$
where $dot$ denotes string concatenation. For this particular $T$, Python's `!r` gives the quoted spelling used in the assignment, and `.format` substitutes it into the template. When the program runs, the assignment restores $T$, formatting reconstructs the two lines without the final newline, and `print` appends $N$. Therefore its exact output is
$
  T."format"(T) dot N=q.
$
The final newline is essential to this equality; it is not being ignored as a formatting convention.

Here the template representation is an ordinary string constant, and formatting performs the diagonal reconstruction at runtime. The general construction's execution of `emit(q)` has been simplified to direct output. Quotation stops the apparent infinite regress: we store a finite description of how to reconstruct the source, and then use that description as data in the very reconstruction it describes.
