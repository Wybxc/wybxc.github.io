#import "/lib.typ": aster-dev, get-collection

#let _blog-posts() = {
  get-collection("blog")
    .filter(entry => entry.id != "index")
    .map(entry => (entry: entry, metadata: entry.metadata()))
    .filter(item => (
      item.metadata.hidden == false and (item.metadata.draft == false or aster-dev == true)
    ))
    .sorted(key: item => item.metadata.pubDate)
    .rev()
}

#let _parse-date(value) = {
  let (year, month, day) = value.split("-").map(int)
  datetime(year: year, month: month, day: day)
}

#let _display-date(value) = {
  _parse-date(value).display("[month repr:short] [day padding:zero], [year]")
}

#let blog-list(limit: none) = {
  let posts = _blog-posts().map(item => [
    #link("/blog/" + item.entry.id + "/")[#item.metadata.title] #_display-date(
      item.metadata.pubDate,
    )
  ])
  if limit != none {
    posts = posts.slice(0, limit)
  }
  list(..posts)
}

#let _archive-style = [
  #metadata(
    ```css
    article:has(> .blog-archive) {
      max-width: 54rem;
    }

    .blog-archive > section {
      display: grid;
      gap: 0.75rem 1.5rem;
      padding-block: 1.25rem;
      border-block-start: 1px solid color-mix(in oklab, var(--color-secondary) 35%, transparent);
    }

    .blog-archive header {
      display: flex;
      flex-wrap: wrap;
      align-items: baseline;
      gap: 0.25rem 0.75rem;
    }

    .blog-archive h3 {
      margin: 0;
      font-size: 1.375rem;
      line-height: 1.35;
    }

    .blog-archive ul {
      display: grid;
      gap: 0.75rem;
      margin: 0;
      padding: 0;
      list-style: none;
    }

    .blog-archive li {
      display: grid;
      gap: 0.125rem 1rem;
      align-items: baseline;
    }

    .blog-archive time,
    .blog-archive small {
      color: var(--color-secondary);
      font-size: 0.875rem;
    }

    .blog-archive time {
      font-variant-numeric: tabular-nums;
      white-space: nowrap;
    }

    .blog-archive a {
      font-size: 1.125rem;
      overflow-wrap: anywhere;
    }

    @media (min-width: 30rem) {
      .blog-archive li { grid-template-columns: 7rem minmax(0, 1fr); }
    }

    @media (min-width: 48rem) {
      .blog-archive > section { grid-template-columns: 5rem minmax(0, 1fr); }
      .blog-archive header { display: block; }
    }
    ```,
  ) <aster-style>
]

#let blog-archive() = {
  let years = (:)
  for item in _blog-posts() {
    let year = item.metadata.pubDate.slice(0, 4)
    years.insert(year, years.at(year, default: ()) + (item,))
  }

  _archive-style
  html.div(class: "blog-archive", {
    for (year, posts) in years {
      let count = posts.len()
      html.section[
        #html.header[
          #html.h3(year)
          #html.small[#count #if count == 1 [post] else [posts]]
        ]
        #html.ul(role: "list", {
          for item in posts {
            let date = _parse-date(item.metadata.pubDate)
            html.li[
              #html.time(datetime: date, date.display("[month repr:short] [day padding:none], [year]"))
              #link("/blog/" + item.entry.id + "/")[#item.metadata.title]
            ]
          }
        })
      ]
    }
  })
}
