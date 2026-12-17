#!/usr/bin/env bash
# Refresh ADA credentials for a service's account in a region.
# Usage: adalogin.sh [--service SERVICE] <REGION_CODE|REGION_NAME|ACCOUNT_ID> [ROLE]
#   SERVICE defaults to api_v1 (see regid.sh); ignored when ACCOUNT_ID is given.
#   ROLE defaults to ReadOnly.
# Examples:
#   adalogin.sh IAD
#   adalogin.sh --service ingestion_v1 IAD Admin

set -euo pipefail

usage() {
    echo "Usage: $(basename "$0") [--service SERVICE] <REGION_CODE|REGION_NAME|ACCOUNT_ID> [ROLE]" >&2
    exit 2
}

service_args=()
positional=()
while [[ $# -gt 0 ]]; do
    case "$1" in
        --service)
            [[ $# -ge 2 && -n "$2" ]] || { echo "Error: --service needs a value" >&2; usage; }
            service_args=(--service "$2"); shift 2 ;;
        --service=*)
            service_args=("$1"); shift ;;
        -h|--help) usage ;;
        -*) echo "Error: unknown option '$1'" >&2; usage ;;
        *) positional+=("$1"); shift ;;
    esac
done

[[ ${#positional[@]} -ge 1 && ${#positional[@]} -le 2 ]] || usage

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [[ "${positional[0]}" =~ ^[0-9]{12}$ ]]; then
    account_id="${positional[0]}"
else
    account_id="$("$script_dir/regid.sh" "${service_args[@]}" "${positional[0]}")"
    if ! [[ "$account_id" =~ ^[0-9]{12}$ ]]; then
        echo "Error: no account ID for '${positional[0]}' (got '${account_id}')" >&2
        exit 1
    fi
fi
role="${positional[1]:-ReadOnly}"

ada credentials update --account "$account_id" --role "$role" --once
