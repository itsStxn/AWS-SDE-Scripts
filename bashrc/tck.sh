#!/usr/bin/env bash
# Open one or more tickets in the ticketing tool.
# Usage: tck.sh <TICKET_ID>...   (one or more; each opens in its own tab)

set -euo pipefail

tck() {
    local rc=0 item

    if [[ $# -eq 0 ]]; then
        echo "usage: tck.sh <TICKET_ID>..." >&2
        return 1
    fi

    for item in "$@"; do
        if [[ -z "${item//[[:space:]]/}" ]]; then
            echo "invalid ticket ID" >&2
            rc=1
            continue
        fi

        firefox "https://t.corp.amazon.com/${item}" >/dev/null 2>&1 && :
    done

    return $rc
}

tck "$@"
