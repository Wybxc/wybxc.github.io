#import "/templates/post.typ": post
#import "/templates/site.typ": site
#show: site.with(title: "About")
#show: post.with(title: "About", pubDate: none)

= About the Site

Welcome to my little corner of the web. This site serves as both a personal blog and an academic portfolio: a place for my research, projects, and occasional musings.

The site is written in #link("https://typst.app/")[Typst]#footnote[
  Markdown leaves me wanting more, while LaTeX often leaves me wishing for less. Typst feels just right.
] and built with #link("https://github.com/Wybxc/aster")[Aster],#footnote[
  Aster grew out of my search for a better way to build this very website. What began as a website redesign somehow turned into writing a static site generator. I wrote about its origins in #link("https://blog.wybxc.cc/blog/aster/")[this post]. There is now a proper #link("https://blog.wybxc.cc/aster/")[documentation site], itself built with Aster.
] a Typst-native static site generator I developed to bring the expressiveness of Typst to the web.

The visual design draws inspiration from the work of Edward Tufte, particularly the use of sidenotes, generous margins, and understated typography.#footnote[
  See #link("https://edwardtufte.github.io/tufte-css/")[Tufte CSS] for a lovely example of how these ideas translate to the web. The sidenotes you are reading are, of course, part of the inspiration.
] I have taken a few liberties along the way, including the choice of #link("https://ctan.org/pkg/mlmodern")[MLModern] as the typeface.#footnote[
  MLModern is a darker variant of Latin Modern. Apparently, years of reading academic papers have made me rather fond of the Computer Modern family.
]

Like most personal websites, this one is a perpetual work in progress. The #link("https://github.com/Wybxc/wybxc.github.io")[source code] is publicly available, should you be curious about how everything fits together.

I hope you enjoy reading these pages as much as I enjoy putting them together.

Happy reading!

= License

Unless otherwise noted, the content on this site is licensed under #link("https://creativecommons.org/licenses/by-nc/4.0/")[Creative Commons Attribution-NonCommercial 4.0 International] (CC BY-NC 4.0).

You are welcome to share and adapt it for non-commercial purposes, provided that you give appropriate credit and indicate any changes you make.

= Contact

You can reach me at #link("mailto:wybxc@stu.pku.edu.cn")[wybxc (at) stu.pku.edu.cn].

Questions, suggestions, and interesting conversations are always welcome.
