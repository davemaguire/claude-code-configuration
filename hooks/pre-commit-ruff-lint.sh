#!/usr/bin/env bash
#
# Pre-commit hook: lint & format-check staged Python files with Ruff.
# Install by symlinking or copying into .git/hooks/pre-commit, or by
# sourcing from an existing pre-commit hook.
#
# Requires: ruff (install via `uv tool install ruff` or `pip install ruff`)

set -euo pipefail

# Collect staged Python files (added, copied, modified, renamed)
staged_files=$(git diff --cached --name-only --diff-filter=ACMR -- '*.py' || true)

if [[ -z "$staged_files" ]]; then
    exit 0
fi

# Determine ruff command — prefer uvx, fall back to ruff on PATH
if command -v uvx &>/dev/null; then
    RUFF="uvx ruff"
elif command -v ruff &>/dev/null; then
    RUFF="ruff"
else
    echo "pre-commit: ruff not found. Install with: uv tool install ruff"
    exit 1
fi

errors=0

# Lint
echo "Running ruff check..."
if ! echo "$staged_files" | xargs $RUFF check --force-exclude; then
    errors=1
fi

# Format check
echo "Running ruff format --check..."
if ! echo "$staged_files" | xargs $RUFF format --check --force-exclude; then
    errors=1
fi

if [[ $errors -ne 0 ]]; then
    echo ""
    echo "Fix lint issues with: ruff check --fix ."
    echo "Fix formatting with:  ruff format ."
    exit 1
fi
