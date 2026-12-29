# thyme

GitHub is `origin`. Push there. The knot is a mirror. Release only on request.

## Boundaries

- The README section on stability lists the public surface. Everything else in `src/` is private.
- glob uses this package. Keep the HTML valid without JavaScript.
- Keep the minimum Typst version in `typst.toml`. CI tests it.
- Write versions with `just bump`. Never move a tag. `just submit` only on request.

## Finish

- Record user-visible changes below `Unreleased` in `CHANGELOG.md`.
- Run `just fmt`, then `just check`. CI runs the same checks.
- Run `just doc` when the manual or a preview changes. See [CONTRIBUTING.md](CONTRIBUTING.md).
