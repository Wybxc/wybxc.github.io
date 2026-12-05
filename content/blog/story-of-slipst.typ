#import "/templates/post.typ": post
#show: post.with(
  title: "The Story of Slipst",
  pubDate: datetime(year: 2026, month: 12, day: 5),
  draft: true,
)

= The Story of Slipst

It's been a while since I built #link("https://typst.app/universe/package/slipst")[slipst], and earlier this year I gave my first talk using it as the presentation tool. Preparing for that talk prompted several improvements to slipst, which made their way into the 0.3 release. Since then, I've also had some interesting discussions with people who use slipst for purposes quite different from my own. I thought it would be nice to share the story of slipst, how it came to be, and some of the things I've learned along the way.

If you're not familiar with it, slipst is a tool for creating presentations in Typst, inspired by #link("https://slipshow.org/")[slipshow]. It structures presentations as a continuous vertical flow of content, progressively revealed and scrolled through as the presentation advances.

== The First Spark of Slipst

One day, while browsing GitHub for interesting projects, I stumbled upon a web-based presentation tool called slipshow. What set it apart from traditional slide-based tools was its vertical scrolling format, a design that felt both intuitive and refreshing. The project used a Markdown dialect for content authoring and sported a clean, minimal aesthetic. What particularly appealed to me was the idea behind its scrolling format: bringing the experience of presenting on a blackboard back into digital presentations.

Think about how one presents a mathematical proof on a blackboard. One begins with a definition, writes down a theorem, and gradually develops its proof underneath. The definition remains available for reference until more space is needed. When preparing a slide-based presentation of the same proof, however, one has to decide where to divide it into slides, taking into account both the progression of the argument and the amount of space available on each slide. Slipshow addresses this by separating two kinds of flow in a presentation: _the flow of content_ and _the flow of actions_. The former concerns the organization of the material itself, while the latter determines when content is revealed and how the viewport moves. A pause marks a point at which we want to stop introducing new material, and scrolling makes room for what comes next.

I immediately found myself wondering: could I build something like this in Typst? Since version 0.13, Typst has had the capability to export to HTML, and its powerful scripting features seemed like a perfect fit for implementing a tool like this. I quickly drafted a prototype of what a slipst document might look like, mimicking the structure of slipshow's Markdown format.

```typst
#import "slipst.typ": *
#show: slipst

= A Title
The first slip. <anchor1>

#pause

The second slip. #up(<anchor1>)
```

Here, `#pause` introduces a pause in the presentation, while `#up` moves the viewport to the beginning of the slip containing the given label. The architecture I had in mind was fairly simple: divide the document into discrete slips at the pause markers, render each slip independently using Typst's HTML export capabilities, and let JavaScript take care of the progression of the presentation. The first challenge was how to slice a Typst document into discrete segments.

== The Undocumented Elements of Typst

I knew that Typst presentation tools like #link("https://typst.app/universe/package/polylux")[Polylux] and #link("https://typst.app/universe/package/touying")[Touying] already implemented heading-based slide splitting, so I started reading through their source code to see how they approached the problem.

Through an everything show rule, a Typst library can receive the entire document body as a content value and perform transformations on it. Presentation instructions can therefore be represented as metadata elements, to be interpreted by the library when it transforms the document.

```typst
#let pause = metadata("slipst-pause")

#let up(label) = metadata((
  slipst-action: (up: label),
))
```

The document body now contains both the material to be presented and the instructions governing its presentation. To divide it into slips, we need to find the underlying sequence of content elements and split it at the pause markers.

There is, however, a curious gap in Typst's documentation. While `content.func()` allows us to obtain the element function associated with a piece of content, some of these functions have no corresponding names in the standard library. Among them are three particularly useful ones for document manipulation: the elements representing a sequence of content, a piece of styled content, and a space.

I borrowed a rather nice technique for obtaining these functions from Andrew15-5 in a #link("https://github.com/typst/typst/issues/7487")[GitHub issue about documenting all possible content functions]:

```typst
#let sequence = [].func()
#let styled = text(red)[].func()
#let space = [ ].func()
```

Since we can construct instances of these elements using ordinary Typst expressions, we can obtain their constructors through `content.func()`. The functions obtained in this way can be compared and called like any other element function.

The `styled` element is particularly interesting. A document body may be wrapped in one or more styled elements, each carrying the styles that apply to its enclosed content. To perform a structural transformation on the document, we need to reach the underlying content and reconstruct its surrounding style wrappers. Slipst does this with a little function called `fmap`:#footnote[
  The #link("https://github.com/Wybxc/slipst/blob/221fc7182f8aaa126de5fa8f12ef143b2689be93/utils.typ")[actual implementation of `fmap`] also handles whitespace and sequences containing a single element.
]

```typst
#let fmap(it, f) = {
  if it.func() == styled {
    styled(fmap(it.child, f), it.styles)
  } else if it.func() == sequence {
    f(it)
  } else {
    it
  }
}
```

The name is borrowed from Haskell's `fmap`, which maps a function over the contents of a functor while preserving its surrounding structure. Here, we lift a transformation on the underlying content into a transformation on styled content, preserving the styles along the way. The transformation itself can concentrate on the sequence of elements it wants to manipulate.

Dividing the sequence into slips is then a matter of folding over its children and starting a new segment whenever we encounter a pause marker. In the earliest prototype, I also experimented with implicitly inserting pauses before headings, but eventually settled on explicit pauses so that the progression of a presentation could be controlled independently of its document structure.

For rendering, I used `html.frame`, which lets Typst typeset a piece of content using its regular layout engine and embed the resulting SVG in an HTML document. The rendering loop in the #link("https://github.com/Wybxc/slipst/commit/972797d736a1ce67ad0bf6cfb31a3cef12c53480")[first working implementation] was remarkably small:

```typc
for (i, slip) in segments.enumerate() {
  html.elem(
    "div",
    attrs: (class: "slip", data-slip: str(i + 1)),
    html.frame(block(width: width, slip.join())),
  )
}
```

Each slip becomes an SVG of a fixed logical width and variable height, enclosed in an ordinary HTML element. JavaScript maintains the index of the current slip and adjusts the opacity of the individual elements accordingly. By keeping the unrevealed slips in the layout, we can reveal new content without changing the positions of the existing slips. The pleasant thing about this architecture is that all the typesetting is done by Typst. The browser only needs to know about the structure of the presentation and the actions that can be performed on it.

== Where Is That Slip?

Implementing `up` presented a slightly more interesting problem. Given a label in the original Typst document, we need to determine the index of its enclosing slip and communicate that information to the browser. We could attempt to collect all the labels by traversing the content structure, but Typst's introspection mechanism offers a much more natural solution.

What we need is a piece of information associated with every document location: the index of the slip to which that location belongs. This is precisely the sort of information a Typst counter can represent. Since counter updates take effect at their positions in the document, we can introduce a custom counter initialized to one and increment it at the end of each slip.

```typst
#let slipst-counter = counter("slipst")
```

Resolving an anchor then becomes a single line of code within a context expression:

```typc
let anchor = slipst-counter.at(label).first()
attrs.insert("data-slip-up", str(anchor))
```

We tend to associate counters with numbering headings, figures, or equations, but their semantics are considerably more general. A counter describes a piece of _document-relative state_, whose value can be queried at different document locations. Here, we have effectively built an index of the presentation by annotating its structure with counter updates. Typst's introspection mechanism takes care of resolving the association between labels and slip indices for us.

On the JavaScript side, the viewport position is derived from the current slip index. The browser looks backwards for the most recent `up` instruction and computes the position from the current layout of its target. This makes backward navigation, window resizing, and restoring a presentation from a URL hash straightforward.

== A Tale of Two Coordinate Systems

One mistake I made in the early development of slipst was to treat the layout of the slips and the layout of the presentation as separate concerns. The former was handled by Typst, while the latter was handled by CSS. In the first version, the CSS responsible for arranging the slips looked roughly like this:

```css
#container {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 2rem;
  padding: 2rem;
}
```

Each slip was rendered as an SVG of width `16cm`, which the browser scaled to fit the available width. The margins and gaps between slips, however, were specified in `rem`. While the contents of the slips scaled with the presentation viewport, these lengths remained independent of it. On a smaller screen, the gaps would occupy a disproportionately large amount of space. A paragraph break within a slip and a pause between two slips could also result in quite different spacing.

I had inadvertently introduced two coordinate systems into the presentation. Resizing the window changed not only the scale of the presentation but also its layout. This is particularly undesirable for a presentation tool: a piece of content that fits within the viewport on my laptop should still fit when I connect to a projector. Unlike a conventional responsive web page, a responsive presentation generally wants to preserve its layout and adapt its scale.

In #link("https://github.com/Wybxc/slipst/commit/6d1bf65a1ab22d5c621841c35a51f20f9e337246")[the development of slipst 0.2], I moved the configuration of margins and spacing into Typst.

```typst
#show: slipst.with(
  width: 16cm,
  spacing: 0.5cm,
  margin: 0.5cm,
)
```

By default, the spacing between slips is obtained from `par.spacing`, so that the document's own styling configuration also determines the spacing between independently rendered pieces of content. The relevant lengths are passed to the browser, numerically expressed in centimeters, through CSS custom properties. The remaining problem is to establish a correspondence between these logical lengths and the lengths used by the browser.

The solution I ended up using was to repurpose the `em` unit. Since the actual text is rendered by Typst as part of the SVGs, I could use the browser's font size to establish a unit of measurement for the presentation itself. I set it to one percent of the width of the presentation viewport:

```css
main {
  width: calc(100vh * 16 / 9);
  height: 100vh;
  font-size: calc(1vh * 16 / 9);

  @media (max-aspect-ratio: 16/9) {
    width: 100vw;
    height: calc(100vw * 9 / 16);
    font-size: 1vw;
  }
}
```

With `1em` corresponding to one hundredth of the viewport width, we can define a CSS expression representing a logical centimeter and use it to express other lengths:

```css
--slip-1cm: calc(1 / var(--slip-width) * 100em);

--relative-spacing: calc(
  var(--slip-spacing) * var(--slip-1cm)
);

--relative-margin: calc(
  var(--slip-margin) * var(--slip-1cm)
);
```

The margins, spacing, and rendered content now scale proportionally with the viewport.#footnote[
  The implementation uses the viewport width as the reference for logical lengths, whereas the width available to the SVGs is reduced by the margins. Both scales remain proportional to the viewport width.
] The same coordinate system later allowed me to extend `up` with an additional vertical displacement expressed in Typst's length units, so that an instruction such as `#up(<anchor1>, dy: 5cm)` can move the viewport into the middle of a slip.

Looking back, the distinction I should have made from the beginning was between the geometry of a presentation and the geometry of its display. The former belongs to the document, while the latter depends on the screen. Typst defines the logical geometry, and the browser determines how it is mapped onto the display. This distinction also becomes important when we want to render the same presentation without a browser, as we will see later.

Around this time, I also switched to bundling the JavaScript and CSS with Bun. The presentation engine could now run entirely offline, a rather desirable property for something one intends to use in front of an audience.#footnote[
  Bundling takes place when building the package for publication. Users of slipst do not need any JavaScript tooling.
]

== When Slips Are Not Enough

Preparing an actual talk with slipst made me appreciate the usefulness of another kind of presentation action. Consider a tree diagram whose branches appear one at a time, or a mathematical expression whose intermediate terms are gradually revealed. In both cases, we want to change a piece of content that has already been presented, rather than introduce another piece of content underneath it.

Since each slip is rendered as an SVG, the natural way to support such animations is to let Typst produce all the intermediate versions of the slip in advance. The browser can then switch between these versions as the presentation progresses. The interface I settled on is similar to the animation interfaces of Beamer, Polylux, and Touying:

```typst
#alter(3)

There are three things we need to consider:

- #uncover("1-")[Correctness]
- #uncover("2-")[Completeness]
- #uncover("3-")[Efficiency]
```

The `alter` declaration specifies the number of versions of the slip, and `uncover` specifies in which versions a particular piece of content should be visible.#footnote[
  The range syntax is borrowed from familiar slide animation interfaces. For example, `"2-5"` means versions two through five, and `"2-"` means the second and all subsequent versions.
] We can implement this using essentially the same idea that we used for slip indices: introduce another counter describing the version of the slip currently being rendered, and make `uncover` a contextual computation that depends on this counter.

```typst
#let alter-counter = counter("slipst-alter")

#let uncover(ranges, body) = context {
  let i = alter-counter.get().first()
  if is-in-ranges(i, ranges) {
    body
  } else {
    hide(body)
  }
}
```

Generating the different versions of the slip is then a matter of placing the same content value into the document multiple times, preceded by different counter updates.

```typc
for i in range(1, alter-num + 1) {
  html.frame({
    alter-counter.update(i)
    block(width: width, body)
  })
}
```

What I particularly like about this implementation is that `body` is the same content value in every iteration of the loop. By placing it in different document environments, we obtain different results from its contextual computations. The same mechanism that allowed us to associate a slip index with a document location now allows us to associate an animation state with it.

On the browser side, I replaced the original flexbox layout with a CSS grid, placing all the versions of a slip in the same grid cell. Each version participates in determining the size of the cell, while opacity determines which version is visible. The space allocated to the slip remains large enough for every version, and the subsequent slips stay in place as the animation progresses.

One little complication arises when using `uncover` with libraries like #link("https://typst.app/universe/package/fletcher")[Fletcher], whose diagram functions operate on ordinary data rather than content. Typst's `context` has a somewhat monadic flavor: we can lift ordinary computations into contextual content, and a contextual computation can itself produce further contextual content, in a manner reminiscent of `join`. But there is no operation for extracting the computed value from contextual content. As a result, even if we supply a custom function for hiding a Fletcher node, `uncover` still wraps its result in content, which Fletcher cannot use.

The workaround I ended up using was to provide a `raw: true` option that suppresses the context wrapper, leaving the caller responsible for establishing the context. We can then use `uncover` with Fletcher by wrapping the entire diagram in a context expression:#footnote[
  The customizable `cover` parameter also gives us the implementation of `only`, which removes content from the layout altogether: `uncover.with(cover: it => none)`.
]

```typst
#let appear = uncover.with(
  cover: fletcher.hide,
  raw: true,
)

#alter(2)

#context diagram(
  node((0, 0), [Root]),
  appear("2-", node((1, 1), [Child])),
  appear("2-", edge((0, 0), (1, 1), "-|>")),
)
```

I'm not particularly happy with this workaround, as it makes the user write rather awkward code for what should be a straightforward composition of two libraries. I've been wondering whether there is a way to get rid of `raw` altogether, but I haven't come up with a satisfactory solution yet. If you happen to know a nicer way of doing this in Typst, I'd love to hear about it.

== One Document, Three Destinations

There was one last thing I wanted from slipst: a convenient way to preview the presentation while writing it. Having to export an HTML file every time I wanted to check a mathematical equation or adjust a diagram was rather inconvenient, especially when #link("https://github.com/Myriad-Dreamin/tinymist")[Tinymist] already provided a perfectly good live preview.

Since most of a slipst document is ordinary Typst content, implementing a static preview turned out to be relatively simple. Instead of transforming the document into HTML, the template returns the original document body, with a page width corresponding to the logical width of the presentation and an automatically determined page height. A pause becomes an ordinary paragraph break, and the animation helpers consult a contextual state indicating whether the document is being rendered in preview mode.

The logical coordinate system we established earlier serves another purpose here. In a static preview, Typst can resolve the absolute lengths of the document at compile time; in an interactive presentation, the browser resolves their scaled counterparts at display time. Both are intended to represent the same geometry. I can therefore use the static preview to get an idea of how much space a piece of content will occupy in the presentation, without having to continuously compile and open an HTML file.

It was a small step from here to supporting PDF handouts.

```typst
#show: slipst.with(handout: true)
```

At the time of the 0.3 release, the distinction between the preview and handout modes was rather modest: the latter simply omitted the explanatory note attached to the preview. A few months later, however, a discussion on the Typst forum about producing A4 handouts made me think more carefully about the distinction.

One of the interesting properties of a slip-based presentation is that its underlying document has a width constraint but no predetermined height. In a conventional slide-based presentation, both dimensions are part of the layout, which makes adapting the material to portrait-oriented paper rather awkward. With slipst, the underlying document can instead be thought of as a _papyrus_: a continuous strip of content that can be viewed through a moving viewport or divided into pages. This makes it particularly attractive for teaching, where the same material may need to be presented in a lecture and distributed to students afterwards.

But should the printed document look exactly like the presentation? One possible approach is to derive the logical width of the presentation from the dimensions and margins of the printed page. The two outputs would then share the same content width, while Typst could handle pagination, headers, footers, and other aspects of the printed document in its usual way. This is particularly appealing if we think of the printed document as the primary material for a lecture and the presentation as an interactive way of navigating through it.

My original design of slipst approached the problem from a slightly different direction. I was primarily concerned with making the preview reflect the presentation, so I treated the logical width as a property of the presentation itself. This makes sense for the preview, but there is no particular reason why a printed handout should be bound by the same layout.

In retrospect, slipst has three rendering targets:

- *Presentation:* an interactive HTML document, whose logical layout is preserved across different screen sizes.
- *Preview:* a static SVG or PDF document, intended to reflect the layout of the presentation.
- *Handout:* a PDF document intended to be read independently of the presentation, potentially with its own pagination and layout.

The latter two may use the same output format, but they serve quite different purposes. This is why slipst has a `handout` parameter in the first place. Detecting whether Typst is exporting to HTML is sufficient to distinguish a presentation from a static document, but it tells us very little about what the static document is for. By making preview mode the default, slipst also allows Tinymist's live preview to work without any additional configuration.

An output format tells us how a document is rendered, but not what it is rendered for. A preview is useful precisely because it preserves the layout of another rendering target. A handout, on the other hand, is a rendering target in its own right. It may benefit from different margins, different spacing, or even page breaks in the middle of a slip. How much freedom to allow in handout mode is still an interesting design question for slipst.

The distinction also helps establish the scope of the library. For instance, one could imagine producing separate student and instructor versions of a handout, with exercises left blank in one and solutions provided in the other. This kind of variation belongs to the content of the document, rather than to the way slipst presents it. Typst already provides the conditional logic necessary to express such variations, and users can implement them independently of the presentation library.

I find this development rather interesting in light of the idea that originally attracted me to slipshow. Separating the flow of content from the flow of actions also gives us an opportunity to separate the content from the particular medium through which it is presented. The absence of pages in a slip-based presentation turns out to be precisely what makes it easier to put the content back onto paper.

== Beyond My Own Presentations

When I started working on slipst, I mostly had my own presentations in mind. I published it on Typst Universe in the hope that someone else might find it useful, but I hadn't given much thought to what other people might eventually do with it.

In late June, I received two emails from slipst users within the same week. The first came from a user who wanted to use slipst for both projected presentations and printed teaching materials. Having evaluated several Typst presentation packages, he had come to appreciate what he called the _papyrus_ approach of slipst. He had thought through how the architecture could accommodate finer control over PDF handouts and had already developed a working modification of the package. It was our subsequent discussion that prompted me to articulate the distinction between the three rendering targets described above.

The second email came from a user who had developed a considerably extended version of slipst and wanted to contribute his changes back to the original project. I suggested that the changes be divided into smaller, self-contained features to make them easier to review. Later that day, he told me that he had opened five pull requests.

It was particularly encouraging to receive these emails because neither user had merely asked me to implement a feature. They had spent time understanding slipst, developing their own ideas about it, and turning those ideas into something that worked. Some of the things they wanted from slipst were things I had barely considered when I first designed the library. It is a rather wonderful experience as a developer to discover that the abstractions you came up with for your own purposes are useful to someone else, sometimes for reasons you hadn't anticipated.

Interestingly, both users had used AI coding assistants to help with parts of the implementation. Someone who has a deep understanding of a particular application of a piece of software may not necessarily be familiar with all the technologies used to implement it. The experience of teaching a class, for instance, can provide a much better understanding of what a presentation tool ought to do than familiarity with the programming language in which it is written. When someone brings that experience to a project, the resulting contribution can be valuable in ways that go well beyond the code itself.

Maintaining an open-source library is, in this sense, a continuation of designing it. When I wrote the first version of slipst, most of its design decisions were simply things that made sense for the kind of presentations I imagined myself giving. Having other people use the library means that some of those decisions have to become more explicit. Which properties of a presentation should be preserved across different rendering targets? Which decisions should belong to the library, and which should be left to its users? These questions become much more interesting when the answers have consequences for people other than myself.

When I think back to how slipst began, I find the whole thing rather lovely. I stumbled upon someone else's little project on GitHub, liked its ideas, and decided to build something inspired by it. A few months later, people I had never met were writing to me about things they had built on top of slipst.
