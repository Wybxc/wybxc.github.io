#import "/components/blog.typ": blog-archive
#import "/templates/site.typ": site

#show: site.with(title: "Blog Posts")

= Blog Posts

#blog-archive()
