# glob

The blog at [blog.0xbf.ch](https://blog.0xbf.ch), written in
[Typst](https://typst.app).

```mermaid
flowchart LR
  posts[posts/*.typ] --> site[site.typ]
  thyme[thyme: theme, feeds] --> site
  site -->|typst bundle| public[(public)]
  public --> image[static-web-server image] --> keel[Keel] --> web[blog.0xbf.ch]
```

[thyme](https://github.com/bfeitknecht/thyme) supplies the theme, the sidenotes
and the feeds. Theme and layout changes belong there.

## Write

1. Copy `posts/_template.typ` to `posts/drafts/<name>.typ`.
2. Preview: `just watch posts/drafts/<name>.typ`.
3. To publish, move the file to `posts/<name>.typ` and add a `#post(...)` entry to `site.typ`.

A post without an entry is not published.

## Develop

```sh
just serve         # live reload on :8080
just compile       # build public/ (examines the fonts first)
just check         # format, fonts, compile
just image         # build the container image
just run           # run it on :8080, with the sws.toml headers
just release       # tag the version in VERSION, CI publishes the image
```

## Layout

```text
site.typ      homepage, feeds, sitemap, mounted posts
posts/        one file or one directory per post
posts/drafts/ posts that are not published yet
fonts/        self-hosted fonts, VERSIONS, SHA256SUMS
assets/       icons
robots.txt    copied into the bundle
llms.txt      copied into the bundle
sws.toml      web server configuration
```

## Versions

| Item                           | Set in                                             |
| ------------------------------ | -------------------------------------------------- |
| Typst                          | `Dockerfile`, `justfile`                           |
| thyme and other Typst packages | `#import` lines                                    |
| fonts                          | `justfile` (`stix_version`, `commit_mono_version`) |
| static-web-server              | `Dockerfile`                                       |
| this site                      | `VERSION`                                          |

Typst Universe supplies the packages. Do not add a local copy.

A font update needs `fontTools` and `brotli`, or `woff2_compress`. Change the
version, then use `just fonts`.

## Deploy

Change `VERSION`, commit, push, then `just release`. GitHub Actions builds the
image. Keel deploys it. Manifests:
[infra](https://github.com/bfeitknecht/infra), `kubernetes/applications/glob`.
