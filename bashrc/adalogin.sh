#!/usr/bin/env bash
# Refresh ADA credentials for the account mapped to a region code.
# Usage: adalogin.sh <REGION_CODE|ACCOUNT_ID> [ROLE]   (ROLE defaults to ReadOnly)
# Example: adalogin.sh IAD ReadOnly

set -euo pipefail

if [[ $# -lt 1 || $# -gt 2 ]]; then
    echo "Usage: $(basename "$0") <REGION_CODE> [ROLE]" >&2
    exit 2
fi

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [[ "$1" =~ ^[0-9]{12}$ ]]; then
    account_id="$1"
else
    account_id="$("$script_dir/regid.sh" "$1")"
fi
role="${2:-ReadOnly}"

ada credentials update --account "$account_id" --role "$role" --once
