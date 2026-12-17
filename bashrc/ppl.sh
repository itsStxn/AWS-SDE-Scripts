#!/usr/bin/env bash
# Open one or more pipelines in Pipelines.
# Usage: ppl.sh <PIPELINE_NAME>...   (one or more; each opens in its own tab)

set -euo pipefail

ppl() {
    local rc=0 item

    if [[ $# -eq 0 ]]; then
        echo "usage: ppl.sh <PIPELINE_NAME>..." >&2
        return 1
    fi

    for item in "$@"; do
        if [[ -z "${item//[[:space:]]/}" ]]; then
            echo "invalid pipeline name" >&2
            rc=1
            continue
        fi

        firefox "https://pipelines.amazon.dev/pipelines-wip/${item}" >/dev/null 2>&1 && :
    done

    return $rc
}

ppl "$@"
