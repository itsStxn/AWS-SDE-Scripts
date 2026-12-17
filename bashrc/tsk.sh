#!/usr/bin/env bash
# Open one or more tasks in Taskei.
# Usage: tsk.sh <TASK_ID>...   (one or more; each opens in its own tab)

set -euo pipefail

tsk() {
    local rc=0 item

    if [[ $# -eq 0 ]]; then
        echo "usage: tsk.sh <TASK_ID>..." >&2
        return 1
    fi

    for item in "$@"; do
        if [[ -z "${item//[[:space:]]/}" ]]; then
            echo "invalid task ID" >&2
            rc=1
            continue
        fi

        firefox "https://taskei.amazon.dev/tasks/${item}" >/dev/null 2>&1 && :
    done

    return $rc
}

tsk "$@"
