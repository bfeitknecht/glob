# glob

GitHub is `origin`. Push there. The knot is a mirror. Run `just release` and `just admin` only on request.

## Boundaries

- `posts/drafts/` belongs to the owner. Do not edit, publish or commit a draft without a request.
- Theme and layout changes belong in thyme. Do not copy a package into this repository.
- Fonts are pinned in `scripts/fonts.sh`. `just generate --fonts` writes `fonts/`. Do not edit it by hand.

## Finish

- Run `just fmt`, then `just check`. CI runs the same checks.
- Look at changes with `just serve`.
