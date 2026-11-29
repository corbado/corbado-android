#!/bin/sh
# Shared lint (corbado/shared-lint), local runs and the pre-commit hook. Runs lint.mjs at the pinned commit PIN,
# checked against SHA256 and cached in the git dir; lint.mjs fetches its current rules from main itself. Without
# access to corbado/shared-lint the hook (--staged) skips, everything else fails. The first run activates the
# repo's pre-commit hook (.githooks) unless core.hooksPath is set already. This file is a copy of
# corbado/shared-lint consumer/lint-shared.sh: bump PIN and SHA256 together (README there, "Pinning").
PIN=d3447f1a2f6c234d1ecf8f8c25085b86970357b6
SHA256=5109008f1f475f4efa64f2f5ee324028c9d862ae60fb45ad17c2e42408a432af
cd "$(git rev-parse --show-toplevel)" || exit 2
dir="$(git rev-parse --path-format=absolute --git-common-dir)/shared-lint"
lint="$dir/lint-$PIN.mjs"
unavailable() {
  case " $* " in *" --staged "*) echo "shared-lint: skipped ($1)" >&2; exit 0 ;; esac
  echo "shared-lint: $1" >&2; exit 2
}
if [ ! -f "$lint" ]; then
  mkdir -p "$dir" &&
    gh api -H "Accept: application/vnd.github.raw" "repos/corbado/shared-lint/contents/lint.mjs?ref=$PIN" \
      > "$lint.tmp" 2>/dev/null &&
    mv "$lint.tmp" "$lint" || { rm -f "$lint.tmp"; unavailable "no access to corbado/shared-lint" "$@"; }
fi
echo "$SHA256  $lint" | shasum -a 256 -c --status ||
  { rm -f "$lint"; echo "shared-lint: lint.mjs at $PIN does not match SHA256" >&2; exit 2; }
runtime="$(command -v node || command -v bun)" || unavailable "needs node or bun" "$@"
# Install scripts are off by policy (ignore-scripts), so an explicit run is what activates the hook.
if [ -z "$(git config core.hooksPath)" ] && [ -f .githooks/pre-commit ]; then
  git config core.hooksPath .githooks && echo "shared-lint: pre-commit hook activated (.githooks)" >&2
fi
exec "$runtime" "$lint" "$@"
