#!/bin/sh
# Shared lint (corbado/shared-lint): fetches the lint and its rules at main into the git directory (never
# tracked) and runs it on this repo; if the fetch fails, the cached copy runs. Arguments go to the lint (--list).
cd "$(git rev-parse --show-toplevel)" || exit 2
d="$(git rev-parse --git-common-dir)/shared-lint"
mkdir -p "$d" && {
  gh api repos/corbado/shared-lint/tarball/main | tar -xzf - --strip-components=1 -C "$d" ||
    echo "shared-lint: fetch failed, using the cached copy" >&2
} && exec node "$d/lint.mjs" "$@"
