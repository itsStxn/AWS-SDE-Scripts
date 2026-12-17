#!/usr/bin/env bash
# List accessible devspaces and open Kiro IDE remote into the selected one.
# Usage: kdsp.sh [SUBDIR]   (SUBDIR under ~/, e.g. kdsp.sh /MyPackage)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../env.sh"

kdsp() {
    local dir="${1:-}"

    local session
    if ! session=$("$SCRIPT_DIR/pdsp.sh"); then
        echo "pdsp failed" >&2
        return 1
    fi

    echo "kdsp: opening Kiro IDE in ${session}${dir}" >&2
    kiro --no-sandbox --reuse-window --folder-uri "vscode-remote://ssh-remote+${session}${REMOTE_HOME:?REMOTE_HOME not set in .env}/${dir}" >/dev/null 2>&1 &
}

kdsp "$@"
