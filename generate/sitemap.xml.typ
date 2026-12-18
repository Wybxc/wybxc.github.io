#import "@preview/exemel:0.1.0": to-xml
#import "/lib.typ": get-collection, route-pages, settings

// Posts with `hidden: true` or `draft: true` are not listed in the Atom feed,
// so keep them out of the sitemap as well.
#let blog-posts = {
  get-collection("blog")
    .filter(entry => entry.id != "index")
    .map(entry => (entry: entry, metadata: entry.metadata()))
}

#let post-path(entry) = "/blog/" + entry.id + "/"

#let public-posts = blog-posts.filter(item => (
  item.metadata.hidden == false and item.metadata.draft == false
))

#let post-dates = {
  public-posts
    .map(item => (post-path(item.entry), item.metadata.pubDate))
    .to-dict()
}

#let post-paths = blog-posts.map(item => post-path(item.entry))

#let paths = {
  route-pages()
    .filter(path => path in post-dates or path not in post-paths)
    .sorted()
}

#let urls = paths.map(path => (
  tag: "url",
  children: (
    (tag: "loc", children: (settings.site.url + path.slice(1),)),
    ..if path in post-dates {
      ((tag: "lastmod", children: (post-dates.at(path),)),)
    } else {
      ()
    },
  ),
))

#let sitemap = (
  tag: "urlset",
  attrs: (xmlns: "http://www.sitemaps.org/schemas/sitemap/0.9"),
  children: urls,
)

#metadata(to-xml(sitemap, pretty: true)) <aster-output>
