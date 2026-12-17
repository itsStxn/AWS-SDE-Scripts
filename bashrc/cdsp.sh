#!/usr/bin/env bash
# List accessible devspaces and open VSCode remote into the selected one.
# Usage: cdsp.sh [SUBDIR]   (SUBDIR under ~/, e.g. cdsp.sh /MyPackage)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../env.sh"

cdsp() {
    local dir="${1:-}"

    local session
    if ! session=$("$SCRIPT_DIR/pdsp.sh"); then
        echo "pdsp failed" >&2
        return 1
    fi

    echo "cdsp: opening VSCode in ${session}${dir}" >&2
    code --no-sandbox --reuse-window --folder-uri "vscode-remote://ssh-remote+${session}${REMOTE_HOME:?REMOTE_HOME not set in .env}/${dir}" >/dev/null 2>&1 &
}

cdsp "$@"
