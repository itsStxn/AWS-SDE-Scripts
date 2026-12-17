#!/usr/bin/env bash
# List accessible devspaces and print the selected one's SESSION ID to stdout.
# Prompts/messages go to stderr so the output can be captured: session=$(pdsp.sh)
# Usage: pdsp.sh

set -euo pipefail

pdsp() {
    # Grab `dsp ls` output; first column is the SSH-able SESSION ID.
    local raw
    if ! raw="$(devspaces ls 2>/dev/null)"; then
        echo "pdsp: 'dsp ls' failed" >&2
        return 1
    fi

    # Keep only devspace rows (SESSION ID starts with 'ds-'), drop header/prompt lines.
    local rows
    rows="$(printf '%s\n' "$raw" | grep -E '^ds-' || true)"

    if [[ -z "$rows" ]]; then
        echo "pdsp: no devspaces found" >&2
        return 1
    fi

    local session
    if command -v fzf >/dev/null 2>&1; then
        # Fuzzy-pick a row, then take its first field (SESSION ID).
        session="$(printf '%s\n' "$rows" | fzf --prompt='devspace> ' --height=40% --reverse || true)"
        session="${session%% *}"
    else
        # Numbered-menu fallback: show the full row, print the chosen session.
        local -a sessions=() labels=()
        local line
        while IFS= read -r line; do
            sessions+=("${line%% *}")
            labels+=("$line")
        done <<< "$rows"

        local i
        for i in "${!labels[@]}"; do
            printf '%2d) %s\n' "$((i + 1))" "${labels[$i]}" >&2
        done

        local choice
        read -r -p "Select devspace [1-${#sessions[@]}]: " choice
        if ! [[ "$choice" =~ ^[0-9]+$ ]] || (( choice < 1 || choice > ${#sessions[@]} )); then
            echo "pdsp: invalid selection" >&2
            return 1
        fi
        session="${sessions[$((choice - 1))]}"
    fi

    if [[ -z "$session" ]]; then
        echo "pdsp: no devspace selected" >&2
        return 1
    fi

    echo "pdsp: connecting to ${session}" >&2
    echo "$session"
}

pdsp
