#!/usr/bin/env bash
#
# Pre-commit hook: lint staged SQL files with SQLFluff (dbt + BigQuery).
# Install by symlinking or copying into .git/hooks/pre-commit, or by
# sourcing from an existing pre-commit hook.
#
# Requires: sqlfluff (install via `uv tool install sqlfluff` or `pip install sqlfluff`)
# For dbt templating: also install `dbt-bigquery` or `sqlfluff[dbt]`

set -euo pipefail

# Collect staged SQL files (added, copied, modified, renamed)
staged_files=$(git diff --cached --name-only --diff-filter=ACMR -- '*.sql' || true)

if [[ -z "$staged_files" ]]; then
    exit 0
fi

# Determine sqlfluff command — prefer uvx, fall back to sqlfluff on PATH
if command -v uvx &>/dev/null; then
    SQLFLUFF="uvx sqlfluff"
elif command -v sqlfluff &>/dev/null; then
    SQLFLUFF="sqlfluff"
else
    echo "pre-commit: sqlfluff not found. Install with: uv tool install sqlfluff"
    exit 1
fi

echo "Running sqlfluff lint..."
if ! echo "$staged_files" | xargs $SQLFLUFF lint --dialect bigquery; then
    echo ""
    echo "Fix lint issues with: sqlfluff fix --dialect bigquery <file>"
    exit 1
fi
