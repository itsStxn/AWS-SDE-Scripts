#!/usr/bin/env bash
#
# log.sh
#
# Shared logging library. Source it from other scripts:
#
#   source "$(dirname "${BASH_SOURCE[0]}")/log.sh"
#   log "something happened"
#
# Behaviour:
#   - Logs go to logs/ next to this file, one file per day (YYYY-MM-DD.log).
#   - Each line is timestamped and tagged with the calling script's name
#     (override by setting LOG_TAG before sourcing).
#   - Lines are also echoed to stderr.
#   - Log files older than LOG_RETENTION_DAYS (default 7) are deleted when
#     this file is sourced.
#   - Logging is best effort: failures never abort the calling script.

# Guard against being sourced more than once.
if [[ -n "${__LOG_SH_LOADED:-}" ]]; then
    return 0
fi
__LOG_SH_LOADED=1

LOG_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/logs"
LOG_TAG="${LOG_TAG:-$(basename "${0%.sh}")}"
LOG_RETENTION_DAYS="${LOG_RETENTION_DAYS:-7}"

log() {
    local line
    line="$(date '+%Y-%m-%d %H:%M:%S') ${LOG_TAG}: $*"
    printf '%s\n' "$line" >&2
    # Resolve the file per call so a run spanning midnight rolls over correctly.
    printf '%s\n' "$line" >>"${LOG_DIR}/$(date '+%Y-%m-%d').log" 2>/dev/null || true
}

# Deletes daily log files whose date (taken from the file name) is more than
# LOG_RETENTION_DAYS days ago. Only touches files named YYYY-MM-DD.log.
log_cleanup() {
    local cutoff file name
    cutoff="$(date -d "${LOG_RETENTION_DAYS} days ago" '+%Y-%m-%d')" || return 0
    for file in "$LOG_DIR"/[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9].log; do
        [[ -f "$file" ]] || continue
        name="$(basename "$file" .log)"
        # ISO dates compare correctly as strings.
        if [[ "$name" < "$cutoff" ]]; then
            rm -f -- "$file" 2>/dev/null || true
        fi
    done
}

mkdir -p "$LOG_DIR" 2>/dev/null || true
log_cleanup
