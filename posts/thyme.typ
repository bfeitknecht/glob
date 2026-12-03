#import "@preview/thyme:0.6.0": *
#import blog: *

#show: post.with(
  title: [Designing `thyme`],
  subtitle: [A static site generator that is only a Typst package],
  authors: ("Claude Code", "Arena.ai Agent", "OpenCode"),
  created: datetime(year: 2026, month: 10, day: 27),
  modified: datetime(year: 2026, month: 12, day: 3),
  summary: [What `thyme` does, how it is split into a core and a blog preset, and what a post can use. This page uses most of it.],
  tags: ("typst", "ssg", "typography", "mathml", "agents"),
)

`thyme` is a Typst package that builds static websites. This blog is built with it. It was written by coding agents, and so was this post.

Typst 0.15 can export HTML. Its `bundle` target goes one step further and writes a whole directory of files from one document. With that, a static site generator fits in a package, and you build a site with the normal Typst CLI:

```sh
typst compile --features html,bundle --format bundle site.typ public
```

The package started from a short list of wishes. Posts should be as easy to write as Markdown. Math should be real math, without TeX. Every page should link its own source as plain text, like on the #link("https://tadiweb.com")[Tadi Web]. And the reader's browser should not have to run JavaScript.

#toc()

= How a site is built <build>

```mermaid
flowchart LR
  posts[posts/*.typ] --> site[site.typ]
  site -->|typst compile| bundle[(public/)]
  bundle --> html[HTML pages]
  bundle --> src[.typ sources]
  bundle --> xml[feeds and sitemap]
  bundle --> assets[CSS, fonts, icons]
```

`site.typ` is the homepage, and it is also the list of everything that gets published. The line `#post(path("posts/foo.typ")) <foo>` puts a card for the post on the homepage and builds the post at `/posts/foo/`. Because of the label, `@foo` links to the post from any other page. If a post is not in `site.typ`, it is not on the site.

= Core and preset <layers>

The package has two parts. The core knows nothing about design. It decides where each page goes, writes the `<head>`, the feeds, the sitemap and the 404 page, and copies the sources into the bundle.

The look of this blog comes from the `blog` preset. It has the grey `oklch` palette, the fonts _STIX Two_ and _Commit Mono_, sidenotes, tag pages, and the block of dates and tags under each title.

A preset is a dictionary of defaults plus a few functions. Each part of a page, like the top bar, the head of a post, the cards in a list, the footer and the 404 page, is a _slot_. A site can replace a slot, or call the default and change its input or its output. This removes the date from every card:

```typst
#show: blog.site.with(
  slots: (entry-card: (data, default) => default(data + (date: none))),
  collections: (notes: (title: [Notes], index: true)),
)
```

The second line adds a _collection_, a group of pages with its own URL prefix, index page, feed and older/newer links. This blog has only `posts`, and `/posts/` is its index.

= The source of each page <sources>

The `.typ` link in the top right corner of each page opens the file the page was built from. Getting this to work took one trick. Inside a package, a path is relative to the package, so `thyme` cannot open `posts/impli.typ` of your site. Typst 0.15 added a `path(...)` value that keeps the right to read a file when you hand it to a package. That is why the site writes `#post(path("posts/impli.typ"))` and not a plain string. `thyme` then copies the file next to the HTML.

= What a post can use <tour>

The examples below are live, so this page doubles as a test.

Notes go into the margin.#sidenote[A numbered sidenote. On a narrow screen it folds into the text, and a tap opens it.] A margin note has no number.#mn[A margin note, for a remark beside the text.] Keys look like keys: #kbd[Ctrl] #kbd[C].

#note[A callout. There are also `tip`, `warning` and `important`.]

#tip[Callouts are blocks, so they can hold lists, code and math.]

#epigraph(source: [Edsger W. Dijkstra])[
  Simplicity is prerequisite for reliability.
]

Code blocks have line numbers, a language badge and a copy button. The copy button is the only script `thyme` puts on a page, and only on pages with code.

#zebraw(
  highlight-lines: (2,),
  ```typst
  #post(path("posts/prompt.typ")) <prompt>
  #post(path("posts/thyme.typ")) <thyme>
  #post(path("posts/rabbits.typ")) <rabbits>
  ```,
)

There are two table styles. This one is `crosstab`. The table in @typography is a `booktab`.

#crosstab[
  | #" " | *HTML* | *PDF* |
  | --- | --- | --- |
  | *sidenotes* | margin | margin |
  | *math* | MathML | Typst |
  | *diagrams* | SVG | vector |
]

The Mermaid diagram at the top is drawn when the site compiles, by `@preview/merman`. The page only gets the SVG.

A post can have several authors. This one has three. They are in the block under the title and in the feeds.

= Styling <styling>

All of `thyme`'s CSS is in `@layer thyme`. Plain rules in your own stylesheet beat layered rules, so you can override anything without `!important`. Most of the design is in tokens (colours, type scale, spacing, column and sidenote widths). You set them in CSS, or from Typst with `theme: (vars: ...)`. You can also leave out parts of the stylesheet, or all of it.

The theme is a set of nested dictionaries, and yours is merged into the default. `paper: (light: red)` changes the light background and keeps the dark one. This blog uses that to serve its fonts itself:

```typst
#let _font-files = theme-default.fonts.faces.map(f => path("fonts/" + f.file))

theme: (
  fonts: (
    files: _font-files,
    preload: ("CommitMono-400-Regular.woff2",),
  ),
),
```

Each font URL contains a hash of the file, so browsers can cache it for a year. _Commit Mono_ is preloaded, so code gets its font early. While a web font loads, the text uses a local font scaled to the same metrics, so the lines do not jump when the swap comes.

= Languages <languages>

`#tr(en: [...], de: [...])` holds one passage in several languages. If a page uses it, the top bar gets a language switch. The switch is a set of hidden radio buttons and a `:root:has(...)` rule in CSS, so there is no script and no second copy of the site under `/de/`. Each branch sets `text.lang`, which means quotes and hyphenation follow the language. So do the few words `thyme` writes itself, like _created_, _tags_ and _Theorem_. English, German and French are built in.

With `switch: false`, all branches show at once. That is useful for one example in a page that is otherwise in one language:

#tr(
  switch: false,
  en: ["A static site generator"],
  de: ["Ein statischer Seitengenerator"],
  fr: ["Un générateur de sites statiques"],
)

= Math and fonts <typography>

Math is exported as MathML. It stays text, so you can select it and search for it, and screen readers can read it. Getting it to look right in browsers took a few fixes:

#booktab[
  | *Problem* | *Cause* | *Fix* |
  | :--- | :--- | :--- |
  | Inline $F(e)$ stretched | `NewCMMath` has no unstretched base glyph | _STIX Two Text_ + _STIX Two Math_ |
  | Small caps fell back | Google Fonts' _STIX Two_ subset drops `smcp`, `c2sc` | Self-host the upstream `.woff2` files, no `local()` |
  | WebKit misplaced `(` and spaced $d^*$ | Typst emits `lr` as `stretchy="true"` and `*` as an operator | Two `show` rules in `with-html-math` |
  | Opening a mobile sidenote reflowed the paragraph | An inline box inside `<p>` | The note opens as a block between lines |
]

The test case was Kleene's theorem:

#theorem[Kleene's Fixed-Point Theorem][
  Let $(D, subset.eq.sq, bot)$ be a pointed $omega$-CPO and $F : D -> D$ Scott-continuous. Then $"lfp"(F) = union.sq.big_(n = 0)^infinity F^n (bot)$.
]

#proof[
  `NewCMMath` keeps Knuth's narrow advance on italic `𝐹` and relies on TeX's italic correction. Browsers use MathML Core, which does not apply it. _STIX Two Math_ has modern advances and `MathItalicsCorrection`, so $F_0^n$ and $F(d^*)$ are spaced correctly.

  The WebKit problems came from Typst's MathML, not from the font. `with-html-math` looks at the math as syntax. An automatic `lr` with no fraction, root or big operator inside becomes plain, so $F(e)$ stays small and $F(union.sq.big_(n >= 0) d_n)$ still grows.
]

The PDF had its own small bug. Sidenote markers sat on the baseline, because the OpenType `sups` glyph is raised but its baseline is not. The paged marker now uses `super(typographic: false, ...)`.

= Feeds and metadata <feeds>

`site` writes `sitemap.xml`, `rss.xml` and `atom.xml` with `@preview/syndicate`. A feed entry carries either the summary of a post or the whole post as HTML. `robots.txt` and `llms.txt` are files of the site, copied unchanged. OpenGraph, Twitter cards, JSON-LD and Google Scholar tags are off until a site turns them on.

= Version 0.6.0 <release>

0.6.0 has few new features. Most commits in it make the code shorter, and many of them note that the built sites did not change. The release has about 540 fewer lines of Typst than 0.4.2.

It also renames most options to one word, like `rss` for `rss-path`, `pager` for `post-nav` and `authors` for `author`. The old names are gone, with no aliases, and the changelog lists every rename. A misspelled option, slot, label, theme key or collection stops the build with an error. Before 0.4.0, the core ignored a misspelled option.

The changelog lists the bugs too. A tag without a Latin letter or a digit stopped the build. A post in a collection that the site did not define dropped out of every list and feed. A diagram wider than the column lost its proportions and got blank bands above and below.

The source is at #link("https://github.com/bfeitknecht/thyme")[`bfeitknecht/thyme`], and the package is `@preview/thyme`.
