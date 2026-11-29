# Agent instructions

Shared lint: `scripts/lint-shared.sh` runs Corbado's shared lint (`corbado/shared-lint`). Run it once after cloning (any Gradle run does too): it activates the pre-commit hook in `.githooks/`, which checks what you commit. CI runs it too and only reports pass or fail; run the script for the details and fix what it lists.
