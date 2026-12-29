#!/usr/bin/env bash
# Regenerate .env.example from .env, keeping comments, blank lines and variable names but dropping the values.
# Usage: scriptsenv.sh
# Note: comment lines are copied as-is, so keep private values out of comments in .env.

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
env_file="$repo_root/.env"
example_file="$repo_root/.env.example"

if [[ ! -f "$env_file" ]]; then
    echo "$(basename "$0"): missing $env_file" >&2
    exit 1
fi

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT

# Lines matching [export ]NAME=value become [export ]NAME=. Everything else is copied unchanged.
sed -E 's/^([[:space:]]*(export[[:space:]]+)?[A-Za-z_][A-Za-z0-9_]*)=.*/\1=/' "$env_file" > "$tmp"

cat "$tmp" > "$example_file"
echo "Wrote $example_file"
