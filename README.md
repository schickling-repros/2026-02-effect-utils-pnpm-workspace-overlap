# effect-utils — overlapping pnpm workspace install rewrites sibling symlink

A minimal reproduction showing that installing in one package workspace can rewrite a dependency symlink in another package.

## Reproduction

```bash
./repro.sh
```

## Expected

Running install in package `b` should not rewrite `packages/a/node_modules/effect`.

## Actual

The symlink target in `packages/a/node_modules/effect` changes from a local `.pnpm/...` path to `../../b/node_modules/.pnpm/...`.

## Versions

- pnpm: 10.x (via `bunx pnpm`)
- Runtime: Bun 1.x (for `bunx`)
- OS: macOS (also expected on Linux)

## Related Issue

https://github.com/overengineeringstudio/effect-utils/issues/254
