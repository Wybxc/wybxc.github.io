#import "/components/blog.typ": blog-list
#import "/components/icons.typ": icon
#import "/components/web.typ": *
#import "/templates/post.typ": post
#import "/templates/site.typ": site
#show: site.with(title: "Jiayi Zhuang")

#aside(block: true)[
  #center[
    #div[
      #render(box(
        clip: true,
        stroke: 0pt,
        radius: 1.5cm,
        width: 3cm,
        height: 3cm,
        image(
          "/assets/images/avatar.jpg",
          height: 3cm,
        ),
      ))
    ]

    *Jiayi Zhuang*

    PhD Student

    Programming Languages Lab, Peking University

    #link("mailto:wybxc@stu.pku.edu.cn")[
      wybxc (at) stu.pku.edu.cn
    ]

    #link(
      "https://scholar.google.com/citations?user=PG5aLyIAAAAJ",
      icon("fa6-brands:google-scholar", color: rgb("#4285f4")),
    )
    #link(
      "https://github.com/Wybxc",
      icon("fa6-brands:github"),
    )
  ]
]

Hello! I'm Jiayi Zhuang (庄嘉毅). Welcome to my homepage.

I am a second-year PhD student at the School of Computer Science, Peking University, where I am a member of the #link("https://pl.cs.pku.edu.cn/en/")[Programming Languages Lab], advised by Prof. #link("https://stonebuddha.github.io")[Di Wang (王迪)] and Prof. #link("https://zhenjiang888.github.io/")[Zhenjiang Hu (胡振江)].

My research interests lie in programming languages and program verification, with a particular focus on connecting rigorous theoretical foundations with practical approaches to building reliable software.

What draws me to this field is the interplay between human reasoning and machine computation. I see programming languages not merely as tools for instructing computers, but as a medium through which we express, structure, and reason about computation. I am interested in how a deeper understanding of programming languages can help us build better software.

I am always happy to exchange ideas and explore new research collaborations. Feel free to get in touch!

#let academic-entry(
  title: none,
  url: none,
  conference: none,
  authors: (),
  description: none,
  widgets: (),
  cover: none,
) = {
  compact(
    image-content-grid({
      darken(render(box(width: 12.35em, height: 10.2em, {
        place(dx: 0.25em, dy: 0.1em, box(
          stroke: 1pt + black.lighten(80%),
          radius: 0.5em,
          width: 12em,
          height: 10em,
          clip: true,
          image(cover, width: 100%, height: 100%),
        ))
        move(dy: 0.6em, box(
          fill: blue.darken(20%),
          inset: 0.4em,
          radius: 0.25em,
          text(fill: white, size: 0.8em, weight: "bold", conference),
        ))
      })))
      div({
        if url != none {
          link(url, strong(title))
        } else {
          strong(title)
        }
        parbreak()
        let authors = authors.map(author => {
          if author == "Jiayi Zhuang" {
            strong[Jiayi Zhuang]
          } else {
            author
          }
        })
        authors.join(", ")
        parbreak()
        emph(description)
        parbreak()
        if type(widgets) == array {
          for widget in widgets {
            widget
            " "
          }
        }
      })
    }),
  )
}

== Publications

#academic-entry(
  title: [A HOL Theorem Proving Interface for C],
  url: "https://dl.acm.org/doi/10.1007/978-3-032-30693-7_8",
  conference: [TASE 2026],
  cover: "/assets/images/hol1.webp",
  authors: (
    "Yiyuan Cao",
    "Jiayi Zhuang",
    "Jinkai Fan",
    "Di Wang",
    "Zhenjiang Hu",
  ),
  description: "Conference paper",
  widgets: (
    [#link("https://doi.org/10.1007/978-3-032-30693-7_8")[DOI]],
  ),
)

#academic-entry(
  title: [C$star$: Unifying Programming and Verification in C],
  url: "https://arxiv.org/pdf/2504.02246",
  conference: [Preprint],
  cover: "/assets/images/cstar1.webp",
  authors: (
    "Yiyuan Cao",
    "Jiayi Zhuang",
    "Houjin Chen",
    "Jinkai Fan",
    "Wenbo Xu",
    "Zhiyi Wang",
    "Di Wang",
    "Qinxiang Cao",
    "Yingfei Xiong",
    "Haiyan Zhao",
    "Zhenjiang Hu",
  ),
  description: "arXiv preprint arXiv:2504.02246",
  widgets: (
    [#link("https://arxiv.org/pdf/2504.02246")[PDF]],
    [#link("https://arxiv.org/bibtex/2504.02246")[BibTeX]],
  ),
)

#academic-entry(
  title: [Breathing New Life into Existing Visualizations: A Natural Language-Driven Manipulation Framework],
  url: "https://arxiv.org/pdf/2404.06039",
  conference: [Preprint],
  cover: "/assets/images/breathing1.webp",
  authors: (
    "Can Liu",
    "Jiacheng Yu",
    "Yuhan Guo",
    "Jiayi Zhuang",
    "Yuchu Luo",
    "Xiaoru Yuan",
  ),
  description: "arXiv preprint arXiv:2404.06039",
  widgets: (
    [#link("https://arxiv.org/pdf/2404.06039")[PDF]],
    [#link("https://arxiv.org/bibtex/2404.06039")[BibTeX]],
  ),
)

== Talks & Posters

#let aplas-src-program = "https://conf.researchr.org/details/aplas-atva-2026/aplas-2026-src-posters/3/Compile-Time-Reflection-via-Multi-Stage-Programming"

#academic-entry(
  title: [Compile-Time Reflection via Multi-Stage Programming],
  url: aplas-src-program,
  conference: [APLAS 2026],
  cover: "/assets/images/aplas-2026-src.webp",
  authors: ("Jiayi Zhuang",),
  description: [APLAS 2026 Student Research Competition (Second Place) \ Hong Kong, December 2026],
  widgets: (
    [#link(aplas-src-program)[Extended Abstract]],
    [#link(aplas-src-program)[Poster]],
    [#link("/talks/aplas-2026-src-slides.pdf")[Slides]],
    [#link(aplas-src-program)[Program]],
    [#link("https://conf.researchr.org/track/aplas-atva-2026/aplas-2026-src-posters#src-winners")[SRC Winners]],
  ),
)

== Recent Blog Posts

#blog-list(limit: 5)
