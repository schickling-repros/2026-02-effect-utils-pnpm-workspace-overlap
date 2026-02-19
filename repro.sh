#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORK_DIR="$ROOT_DIR/tmp/work"

rm -rf "$WORK_DIR"
mkdir -p "$WORK_DIR"/packages/{a,b,shared}

cat > "$WORK_DIR"/packages/shared/package.json <<'JSON'
{
  "name": "@repro/shared",
  "version": "0.0.0",
  "private": true,
  "type": "module"
}
JSON

cat > "$WORK_DIR"/packages/a/package.json <<'JSON'
{
  "name": "@repro/a",
  "version": "0.0.0",
  "private": true,
  "type": "module",
  "dependencies": {
    "@repro/shared": "workspace:*"
  },
  "devDependencies": {
    "effect": "3.19.15"
  }
}
JSON

cat > "$WORK_DIR"/packages/b/package.json <<'JSON'
{
  "name": "@repro/b",
  "version": "0.0.0",
  "private": true,
  "type": "module",
  "dependencies": {
    "@repro/a": "workspace:*",
    "@repro/shared": "workspace:*"
  },
  "devDependencies": {
    "effect": "3.19.15"
  }
}
JSON

cat > "$WORK_DIR"/packages/a/pnpm-workspace.yaml <<'YAML'
packages: [., ../shared]
YAML

cat > "$WORK_DIR"/packages/b/pnpm-workspace.yaml <<'YAML'
packages: [., ../a, ../shared]
YAML

(
  cd "$WORK_DIR"/packages/a
  bunx pnpm install --lockfile-only >/dev/null
  bunx pnpm install >/dev/null
)

before="$(readlink "$WORK_DIR"/packages/a/node_modules/effect)"

(
  cd "$WORK_DIR"/packages/b
  bunx pnpm install --lockfile-only >/dev/null
  bunx pnpm install >/dev/null
)

after="$(readlink "$WORK_DIR"/packages/a/node_modules/effect)"

echo "before=$before"
echo "after=$after"

if [[ "$before" == "$after" ]]; then
  echo "Repro did not trigger: expected symlink target rewrite" >&2
  exit 1
fi

echo "Reproduced: installing in b rewrites a/node_modules/effect symlink target"
