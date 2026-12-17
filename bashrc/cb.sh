#!/usr/bin/env bash
# Open one or more packages in Code Browser.
# Usage: cb.sh <PACKAGE_NAME>...   (one or more; each opens in its own tab)

set -euo pipefail

cb() {
    local rc=0 item

    if [[ $# -eq 0 ]]; then
        echo "usage: cb.sh <PACKAGE_NAME>..." >&2
        return 1
    fi

    for item in "$@"; do
        if [[ -z "${item//[[:space:]]/}" ]]; then
            echo "invalid package name" >&2
            rc=1
            continue
        fi

        firefox "https://code.amazon.com/packages/${item}" >/dev/null 2>&1 && :
    done

    return $rc
}

cb "$@"
