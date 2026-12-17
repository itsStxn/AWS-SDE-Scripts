#!/usr/bin/env bash
# Open an AWS account's management page in Isengard.
# Usage: isen.sh [--service SERVICE] <ACCOUNT_ID|REGION_CODE|REGION_NAME>
#   ACCOUNT_ID is 12 digits; anything else is resolved via regid.sh.
#   SERVICE defaults to api_v1 (see regid.sh); ignored when ACCOUNT_ID is given.

set -euo pipefail

usage() {
    echo "Usage: $(basename "$0") [--service SERVICE] <ACCOUNT_ID|REGION_CODE|REGION_NAME>" >&2
    return 2
}

isen() {
    local -a service_args=()
    local target=""

    while [[ $# -gt 0 ]]; do
        case "$1" in
            --service)
                [[ $# -ge 2 && -n "$2" ]] || { echo "Error: --service needs a value" >&2; usage; return; }
                service_args=(--service "$2"); shift 2 ;;
            --service=*)
                service_args=("$1"); shift ;;
            -h|--help) usage; return ;;
            -*) echo "Error: unknown option '$1'" >&2; usage; return ;;
            *)
                [[ -z "$target" ]] || { echo "Error: more than one account/region given" >&2; usage; return; }
                target="$1"; shift ;;
        esac
    done

    [[ -n "$target" ]] || { usage; return; }

    local accountID="$target"
    if ! [[ $accountID =~ ^[0-9]{12}$ ]]; then
        local script_dir
        script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
        accountID="$("$script_dir/regid.sh" "${service_args[@]}" "$target")" || return 1

        if ! [[ $accountID =~ ^[0-9]{12}$ ]]; then
            echo "No account ID for region '${target}' (got '${accountID}')" >&2
            return 1
        fi
    fi

    firefox "https://isengard.amazon.com/manage-accounts/${accountID}/manage" >/dev/null 2>&1 && :
}

isen "$@"
