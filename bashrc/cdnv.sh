#!/usr/bin/env bash
# Open VSCode remote into a cloud desktop.
# Usage: cdnv.sh <arm|x86> [SUBDIR]   (SUBDIR under ~/workplace/)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../env.sh"

cdnv() {
    local dir="${2:-}"
    local env

    if ! env=$("$SCRIPT_DIR/pdnv.sh" "${1:-}"); then
        echo "pdnv failed" >&2
        return 1
    fi

    code --no-sandbox --reuse-window --folder-uri "vscode-remote://ssh-remote+${env}${REMOTE_HOME:?REMOTE_HOME not set in .env}/workplace/${dir}" >/dev/null 2>&1 &
}

cdnv "$@"
