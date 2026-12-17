#!/usr/bin/env bash
# Run a dsp management subcommand against an interactively-selected devspace.
# Usage: mdsp.sh <SUBCOMMAND>   (e.g. stop, start, restart, status)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

mdsp() {
    local cmd="${1:-}"
    if [[ -z "$cmd" ]]; then
        echo "mdsp: usage: mdsp <subcommand>  (e.g. stop, start, restart)" >&2
        return 1
    fi

    local session
    if ! session=$("$SCRIPT_DIR/pdsp.sh"); then
        echo "pdsp failed" >&2
        return 1
    fi

    echo "mdsp: running 'dsp ${cmd} ${session}'" >&2
    # Intentionally unquoted so multi-word subcommands (e.g. "stop --force") split.
    # shellcheck disable=SC2086
    devspaces ${cmd} "$session"
}

mdsp "$@"
