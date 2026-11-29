#!/bin/sh
# Shared lint (corbado/shared-lint), local runs. Runs lint.mjs at the pinned commit PIN, checked against SHA256 and
# cached in the git dir; lint.mjs fetches the current rules from main itself. This file is a copy of
# corbado/shared-lint consumer/lint-shared.sh: bump PIN and SHA256 together (README, "Pinning").
PIN=6ecfe324a0593917ec3b841162e5b73975d8fa75
SHA256=60e5ed1bc33ebdd6f07713ae796760279ac99a22e0191e9decce44811cfd4127
cd "$(git rev-parse --show-toplevel)" || exit 2
dir="$(git rev-parse --path-format=absolute --git-common-dir)/shared-lint"
lint="$dir/lint-$PIN.mjs"
if [ ! -f "$lint" ]; then
  mkdir -p "$dir" &&
    gh api -H "Accept: application/vnd.github.raw" "repos/corbado/shared-lint/contents/lint.mjs?ref=$PIN" > "$lint.tmp" &&
    mv "$lint.tmp" "$lint" || { rm -f "$lint.tmp"; echo "shared-lint: cannot fetch lint.mjs at $PIN" >&2; exit 2; }
fi
echo "$SHA256  $lint" | shasum -a 256 -c --status ||
  { rm -f "$lint"; echo "shared-lint: lint.mjs at $PIN does not match SHA256" >&2; exit 2; }
exec "$(command -v node || command -v bun)" "$lint" "$@"
