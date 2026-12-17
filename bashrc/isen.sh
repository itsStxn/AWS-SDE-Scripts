#!/usr/bin/env bash
# Open an AWS account's management page in Isengard.
# Usage: isen.sh <ACCOUNT_ID|REGION_CODE|REGION_NAME>
#   ACCOUNT_ID is 12 digits; anything else is resolved via regid.sh.

set -euo pipefail

isen() {
    local accountID="${1:-}"

    if ! [[ $accountID =~ ^[0-9]{12}$ ]]; then
        local script_dir
        script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
        accountID="$("$script_dir/regid.sh" "$accountID")" || return 1

        if ! [[ $accountID =~ ^[0-9]{12}$ ]]; then
            echo "No account ID for region '${1:-}' (got '${accountID}')" >&2
            return 1
        fi
    fi

    firefox "https://isengard.amazon.com/manage-accounts/${accountID}/manage" >/dev/null 2>&1 && :
}

isen "$@"
