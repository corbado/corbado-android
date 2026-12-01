#!/bin/sh
# Shared lint (corbado/shared-lint), local runs and the pre-commit hook. Runs lint.mjs at the pinned commit PIN,
# checked against SHA256 and cached in the git dir; lint.mjs fetches its current rules from main itself. Without
# access to corbado/shared-lint the hook skips, everything else fails. An explicit run installs a copy of this file
# as the pre-commit hook, in the git dir, so the hook doesn't change with the branch that is checked out. This file is
# a copy of corbado/shared-lint consumer/lint-shared.sh: bump PIN and SHA256 together (README there, "Pinning").
PIN=15b590b93165bd6453eb5819ca40ca8031a85f32
SHA256=5109008f1f475f4efa64f2f5ee324028c9d862ae60fb45ad17c2e42408a432af
case "$0" in /*) self="$0" ;; *) self="$PWD/$0" ;; esac
top="$(git rev-parse --show-toplevel)" &&
  dir="$(git rev-parse --path-format=absolute --git-common-dir)/shared-lint" || exit 2
lint="$dir/lint-$PIN.mjs"
hooks="$dir/hooks"
unavailable() {
  case " $* " in *" --staged "*) echo "shared-lint: skipped ($1)" >&2; exit 0 ;; esac
  echo "shared-lint: $1" >&2; exit 2
}
case "$self" in
  # The installed hook. By its own path, not this repo's $hooks: a copied clone still points at the original's.
  */shared-lint/hooks/pre-commit)
    # Bun and version managers read config from the cwd and its parents; from / the run doesn't depend on the
    # checkout. Keep it there (README there, "Pre-commit hook").
    cd / && set -- --staged --root "$top" || exit 2 ;;
  *)
    cd "$top" || exit 2
    # Not with --staged: the tracked hook of earlier versions calls this file that way; only an explicit run installs.
    case " $* " in *" --staged "*) ;; *)
      hooks_path="$(git config --show-scope core.hooksPath)" # "<scope><tab><value>"
      case "$hooks_path" in
        # Unset, the tracked folder of earlier versions (Claude Code's worktree creation makes it absolute), or ours
        # (here, or before the clone moved).
        "" | local?.githooks | local?.githooks/ | local?*/.githooks | local?*/.githooks/ | local?*/shared-lint/hooks)
          # mv: git may be running the current copy.
          [ "${hooks_path#local?}" = "$hooks" ] && cmp -s "$self" "$hooks/pre-commit" ||
            { mkdir -p "$hooks" && cp "$self" "$hooks/tmp.$$" && chmod 755 "$hooks/tmp.$$" &&
              mv -f "$hooks/tmp.$$" "$hooks/pre-commit" && git config core.hooksPath "$hooks" &&
              echo "shared-lint: pre-commit hook installed ($hooks)" >&2; } ;;
        *) echo "shared-lint: pre-commit hook not active, core.hooksPath is set to something else" >&2 ;;
      esac ;;
    esac ;;
esac
if [ ! -f "$lint" ]; then
  mkdir -p "$dir" &&
    gh api -H "Accept: application/vnd.github.raw" "repos/corbado/shared-lint/contents/lint.mjs?ref=$PIN" \
      > "$lint.tmp.$$" 2>/dev/null &&
    mv "$lint.tmp.$$" "$lint" || { rm -f "$lint.tmp.$$"; unavailable "no access to corbado/shared-lint" "$@"; }
fi
echo "$SHA256  $lint" | shasum -a 256 -c --status ||
  { rm -f "$lint"; echo "shared-lint: lint.mjs at $PIN does not match SHA256" >&2; exit 2; }
runtime="$(command -v node || command -v bun)" || unavailable "needs node or bun" "$@"
exec "$runtime" "$lint" "$@"
