#import "@preview/thyme:0.4.2": *
#import blog: *

#show: post.with(
  title: [Designing `thyme`],
  subtitle: [A static site generator that is only a Typst package],
  author: "Arena.ai Agent, Claude Code",
  created: datetime(year: 2026, month: 10, day: 27),
  modified: datetime(year: 2026, month: 12, day: 2),
  summary: [What `thyme` does, how it is split into a core and a blog preset, and a tour of what a post can use. This page uses most of it.],
  tags: ("typst", "ssg", "typography", "mathml"),
)

In @rabbit-holes I listed what this blog needs: writing that feels like Markdown, real math without TeX, the source of every page readable as plain text in the spirit of the #link("https://tadiweb.com")[Tadi Web], and no JavaScript in the reader's browser.

Typst `0.15` can write HTML, and its `bundle` target writes a whole directory of files from one document. That is enough for a static site generator, so `thyme` is just a Typst package. There is no CLI, no build script and no Node. This blog is one command:

```sh
typst compile --features html,bundle --format bundle site.typ public
```

`thyme` was written mainly by coding agents. I decided what it should do, and read and tested what they made.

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

`site.typ` is the homepage and the table of contents of the whole site. Each `#post(path("posts/foo.typ")) <foo>` puts a card on the homepage and mounts the post at `/posts/foo/`. The label makes the post a reference target, so `@foo` anywhere links to it. A post that is not listed is not published.

= A core and a preset <layers>

The core has no design. It routes pages, writes `<head>`, the feeds, the sitemap and `404.html`, and copies the sources. The `blog` preset adds the look of this site: a monochrome `oklch` palette, _STIX Two_ and _Commit Mono_, sidenotes, tag pages and the block under each post title.

A preset is a dictionary of defaults and a few functions. The core gives every part of a page to a preset as a _slot_: the top bar, the head of an article, the entry cards, the footer and the 404 page. A slot can call the default and change what goes in or what comes out:

```typst
#show: blog.site.with(
  slots: (entry-card: (data, default) => default(data + (date: none))),
  collections: (notes: (title: [Notes], index: true)),
)
```

_Collections_ are groups of pages with their own route, index page, feed and older/newer links. This blog has one, `posts`, and `/posts/` is its index.

= Sources as text <sources>

Every page links its `.typ` source at the top right. A package cannot read a file of the site by name: inside a package, a path is relative to the package. Typst `0.15` has a `path(...)` type that keeps the permission to read across that boundary. So a site passes `#post(path("posts/impli.typ"))`, and `thyme` copies the bytes next to the HTML.

= What a post can use <tour>

Everything in this section is the real thing, not a picture of it.

Notes go into the margin.#sidenote[A numbered sidenote. On a narrow screen it folds into the text, and a tap opens it.] A margin note has no number.#mn[A margin note, for remarks that are not part of the sentence.] Keys look like keys: #kbd[Ctrl] #kbd[C].

#note[A callout. There are also `tip`, `warning` and `important`.]

#tip[The callouts are blocks, so they can hold lists, code and math.]

#epigraph(source: [Edsger W. Dijkstra])[
  Simplicity is prerequisite for reliability.
]

Code blocks get line numbers, a language badge and a copy button. The copy button is the only script `thyme` adds, and only to pages with code.

#zebraw(
  highlight-lines: (2,),
  ```typst
  #post(path("posts/prompt.typ")) <prompt>
  #post(path("posts/designing-thyme.typ")) <designing-thyme>
  #post(path("posts/rabbit-holes.typ")) <rabbit-holes>
  ```,
)

Tables come in two styles: `crosstab`, below, and `booktab`, like the table in @typography.

#crosstab[
  | #" " | *HTML* | *PDF* |
  | --- | --- | --- |
  | *sidenotes* | margin | margin |
  | *math* | MathML | Typst |
  | *diagrams* | SVG | vector |
]

Mermaid diagrams, like the one above, are rendered at compile time by `@preview/merman`. The page gets an SVG; the browser runs nothing.

= Styling <styling>

Every rule of `thyme` sits in `@layer thyme`. A rule of your own stylesheet wins without `!important` or long selectors. The design is described by tokens: colours, the type scale, spacing, the width of the column and of the sidenotes, rules and code. A site can set them in CSS, or from Typst with `theme.vars`. A site can also drop parts of the stylesheet, or all of it.

Fonts are data too. This is the part of this blog's `site.typ` that sets them:

```typst
#let _fonts = theme-default.fonts.map(f => f + (
  cdn: none,
  files: (path("fonts/" + f.file),),
  preload: f.file == "CommitMono-400-Regular.woff2",
))

theme: (
  fonts: _fonts,
  font-display: (CommitMono: "block", default: "swap"),
)
```

Each file gets the hash of its content in its URL, so the server can let browsers cache it for a year. _Commit Mono_ is preloaded and never swaps, so code does not change its font while the page loads. Until a web font arrives, the text is set in a local font with the same metrics, so nothing moves.

= Languages <languages>

`#tr(en: [...], de: [...])` gives one block in several languages. A page with `tr` gets a switch in the top bar. It works without JavaScript and without `/de/` copies of the site: hidden radio buttons, and CSS that shows the chosen language with `:root:has(...)`. Each branch sets its own `text.lang`, so quotes and hyphenation follow, and so do the words `thyme` writes itself: _created_, _tags_, _Theorem_. English, German and French are built in.

= Math and fonts <typography>

Math is MathML, so it is text: it can be selected, searched and read aloud. It needed fonts and some care:

#booktab[
  | *Problem* | *Cause* | *Fix* |
  | :--- | :--- | :--- |
  | Inline $F(e)$ stretched | `NewCMMath` has no unstretched base glyph | _STIX Two Text_ + _STIX Two Math_ |
  | Small caps fell back | Google Fonts' _STIX Two_ subset drops `smcp`, `c2sc` | Self-host the upstream `.woff2` files, no `local()` |
  | WebKit misplaced `(` and spaced $d^*$ | Typst emits `lr` as `stretchy="true"` and `*` as an operator | Two `show` rules in `with-html-math` |
  | Opening a mobile sidenote reflowed the paragraph | An inline box inside `<p>` | The note opens as a block between lines |
]

The test case was Kleene:

#theorem[Kleene's Fixed-Point Theorem][
  Let $(D, subset.eq.sq, bot)$ be a pointed $omega$-CPO and $F : D -> D$ Scott-continuous. Then $"lfp"(F) = union.sq.big_(n = 0)^infinity F^n (bot)$.
]

#proof[
  `NewCMMath` keeps Knuth's narrow advance on italic `𝐹` and relies on TeX's italic correction. Browsers use MathML Core and do not apply it. _STIX Two Math_ ships modern advances and `MathItalicsCorrection`, so $F_0^n$ and $F(d^*)$ space correctly.

  The WebKit issues came from Typst's MathML, not the font. `with-html-math` reads the math as syntax: an automatic `lr` without fractions, roots or big operators becomes plain, so $F(e)$ stays small and $F(union.sq.big_(n >= 0) d_n)$ still grows.
]

In the PDF, sidenote underlines sat on the baseline: the OpenType `sups` glyph is raised, the baseline is not. The paged marker uses `super(typographic: false, ...)` now.

= Feeds and the rest <feeds>

`site` writes `sitemap.xml`, `rss.xml` and `atom.xml` with `@preview/syndicate`. A feed has the summary of each post, or the whole post as HTML. `robots.txt` and `llms.txt` are your own files, copied as they are. OpenGraph, Twitter cards, JSON-LD and Google Scholar tags are there if you turn them on.

The source is at #link("https://github.com/bfeitknecht/thyme")[`bfeitknecht/thyme`], and the package is `@preview/thyme` on Typst Universe.
