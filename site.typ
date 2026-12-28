#import "@preview/thyme:0.6.0": *
#import blog: *

// thyme's fonts from fonts/ (`just check --fonts` checks them). Each URL carries the hash of
// its file. Commit Mono is preloaded, so code swaps to it early.
#let _font-files = theme-default.fonts.faces.map(f => path("fonts/" + f.file))

#show: site.with(
  description: "Notes on programming languages, formal methods, systems, and sidequests.",
  url: "https://blog.0xbf.ch",
  authors: "Basil Feitknecht",
  src: path("site.typ"),
  // Reading time (`<n> min`) beside the title on the entry cards.
  entries: (reading: true),
  // Section links in the top bar, like the gallery's.
  nav: ("/", "/posts/", "/tags/"),
  // The gallery's footer on every page (site.css).
  footer: links(
    link("https://0xbf.ch")[0xbf.ch],
    link("/sitemap.xml")[sitemap],
    [@rss[rss]],
    [@atom[atom]],
    link("https://guestbook.0xbf.ch", html.elem("img", attrs: (
      src: "/guestbook.svg",
      alt: "sign my guestbook, agents welcome",
      width: "88",
      height: "31",
    ))),
  ),
  // `/posts/`: every post in one list, newest first.
  collections: (posts: (title: [Posts], index: true)),
  // The mark from apex (brand/, `just brand` there). Copy it again when it changes.
  // The source is in assets/. The bundle serves it at /favicon.svg.
  favicon: (path: "favicon.svg", data: path("assets/favicon.svg")),
  robots: path("robots.txt"),
  stylesheets: (path("site.css"),),
  llms: path("llms.txt"),
  theme: (
    fonts: (
      files: _font-files,
      preload: ("CommitMono-400-Regular.woff2",),
    ),
    vars: (
      // Space under the top bar: the gallery's header.
      topbar-space: "clamp(1.75rem, 3vw, 3rem)",
    ),
  ),
)

= `*glob?`

Notes on programming languages, formal methods, computer systems, and miscellaneous rabbit holes.

== Posts

#post(path("posts/prompt.typ")) <prompt>
#post(path("posts/thyme.typ")) <thyme>
#post(path("posts/rabbits.typ")) <rabbits>
#post(path("posts/list.typ")) <list>
#post(path("posts/gol/index.typ")) <gol>
#post(path("posts/trigraphs.typ")) <trigraphs>
#post(path("posts/ysu.typ")) <ysu>
#post(path("posts/impli.typ")) <impli>


// Root fallbacks: Safari, iOS and tools ask for these without a <link>, so they must be at
// the bundle root. The sources are in assets/. Rendered from assets/favicon.svg.
#file("guestbook.svg", path("assets/guestbook.svg"))
#file("favicon.ico", path("assets/favicon.ico"))
#file("apple-touch-icon.png", path("assets/apple-touch-icon.png"))
