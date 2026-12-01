# Agent instructions

Shared lint: `scripts/lint-shared.sh` runs Corbado's shared lint (`corbado/shared-lint`). Run it once in every clone, existing ones included: it installs the pre-commit hook, which checks what you commit. CI runs it too and only reports pass or fail; run the script for the details and fix what it lists.
