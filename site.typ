#import "@preview/thyme:0.4.2": *
#import blog: *

// thyme's fonts from fonts/ (`just check --fonts` checks them). Each URL carries the hash of
// its file. Commit Mono is preloaded and never swaps: the code does not flicker.
#let _fonts = theme-default.fonts.map(f => (
  f
    + (
      cdn: none,
      files: (path("fonts/" + f.file),),
      preload: f.file == "CommitMono-400-Regular.woff2",
    )
))

#show: site.with(
  description: "Notes on programming languages, formal methods, systems, and sidequests.",
  url: "https://blog.0xbf.ch",
  author: "Basil Feitknecht",
  src: path("site.typ"),
  // Reading time (`<n> min`) beside the title on the entry cards.
  show-reading: true,
  // Section links in the top bar, like the gallery's.
  nav: ("/", "/posts/", "/tags/"),
  // The gallery's footer on every page (site.css).
  footer: links(
    link("https://0xbf.ch")[0xbf.ch],
    link("/sitemap.xml")[sitemap],
    [@rss[rss]],
    [@atom[atom]],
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
    fonts: _fonts,
    font-display: (CommitMono: "block", default: "swap"),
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
#post(path("posts/designing-thyme.typ")) <designing-thyme>
#post(path("posts/rabbit-holes.typ")) <rabbit-holes>
#post(path("posts/list.typ")) <list>
#post(path("posts/gol/index.typ")) <gol>
#post(path("posts/trigraphs.typ")) <trigraphs>
#post(path("posts/yak-shaving.typ")) <yak-shaving>
#post(path("posts/impli.typ")) <impli>


// Root fallbacks: Safari, iOS and tools ask for these without a <link>, so they must be at
// the bundle root. The sources are in assets/. Rendered from assets/favicon.svg.
#file("favicon.ico", path("assets/favicon.ico"))
#file("apple-touch-icon.png", path("assets/apple-touch-icon.png"))
