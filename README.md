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

1. Run `just new <name>`. It makes `posts/drafts/<name>.typ`.
2. Preview: `just serve posts/drafts/<name>.typ`.
3. To publish, move the file to `posts/<name>.typ` and add a `#post(...)` entry to `site.typ`.

A post without an entry is not published.

## Develop

```sh
just serve             # live reload on http://127.0.0.1:8080
just build             # build public/
just check             # everything CI runs: format, font checksums, build
just build --run       # build the image and run it with the sws.toml headers
just release --patch   # tag the next version (or --minor, --major), CI publishes the image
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

| Item                           | Set in                           |
| ------------------------------ | -------------------------------- |
| Typst                          | `Dockerfile`, `flake.lock`       |
| thyme and other Typst packages | `#import` lines                  |
| fonts                          | `scripts/fonts.sh`, `Dockerfile` |
| static-web-server              | `Dockerfile`                     |
| this site                      | Git tag                          |

Typst Universe supplies the packages. Do not add a local copy.

A font update needs `fontTools` and `brotli`, or `woff2_compress`. Change the
version, then run `just generate --fonts`.

## Deploy

Commit, push, then `just release --patch` (or `--minor`, `--major`). GitHub Actions builds the
image. Keel deploys it. Manifests:
[infra](https://github.com/bfeitknecht/infra), `kubernetes/applications/glob`.

## License

[MIT](LICENSE) for the code. The posts and their images are not covered: all rights reserved.
