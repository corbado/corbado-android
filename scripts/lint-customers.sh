#!/bin/sh
# Customer-name lint (corbado/customer-names): fetches the lint and the list at main into the git directory (never
# tracked) and runs it on this repo; if the fetch fails, the cached copy runs. Arguments go to the lint (--list).
cd "$(git rev-parse --show-toplevel)" || exit 2
d="$(git rev-parse --git-common-dir)/customer-names"
mkdir -p "$d" && {
  gh api repos/corbado/customer-names/tarball/main | tar -xzf - --strip-components=1 -C "$d" ||
    echo "customer-names: fetch failed, using the cached copy" >&2
} && exec node "$d/lint.mjs" "$@"
