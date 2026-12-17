#!/usr/bin/env bash
#
# lockout.sh
#
# Secures the laptop when the owner is not detected:
#   1. Hides all open windows (best effort; X11/XWayland only).
#   2. Locks the session so a password is required on resume.
#   3. Suspends the laptop.
#
# Locking is the security-critical step; hiding windows is cosmetic and must
# never prevent the lock or suspend from happening.

set -uo pipefail

# Shared logging (daily files in logs/, auto-cleanup). If it can't be loaded,
# fall back to stderr so locking/suspending still happens.
# shellcheck source=log.sh
if ! source "$(dirname "${BASH_SOURCE[0]}")/log.sh" 2>/dev/null; then
    log() { printf '%s lockout: %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*" >&2; }
    log "WARNING: log.sh not found; logging to stderr only"
fi

hide_windows() {
    if ! command -v wmctrl >/dev/null 2>&1; then
        log "wmctrl not installed; skipping window hiding"
        return
    fi
    if ! wmctrl -k on 2>/dev/null; then
        log "wmctrl failed (unsupported on Wayland?); skipping window hiding"
    fi
}

lock_session() {
    # Lock only our own session. (`loginctl lock-sessions`, plural, locks all
    # sessions and polkit requires admin auth for it, causing a password prompt.)
    if loginctl lock-session ${XDG_SESSION_ID:+"$XDG_SESSION_ID"} 2>/dev/null; then
        return 0
    fi
    # GNOME (X11/Wayland): ask the shell's screensaver to lock directly.
    if command -v gdbus >/dev/null 2>&1 && gdbus call --session \
        --dest org.gnome.ScreenSaver --object-path /org/gnome/ScreenSaver \
        --method org.gnome.ScreenSaver.Lock >/dev/null 2>&1; then
        return 0
    fi
    # Fallback for environments without logind session tracking.
    if command -v xdg-screensaver >/dev/null 2>&1 && xdg-screensaver lock 2>/dev/null; then
        return 0
    fi
    return 1
}

main() {
    log "owner not detected"

    log "hiding all open windows"
    hide_windows

    log "locking session"
    if ! lock_session; then
        log "ERROR: failed to lock session"
    fi

    # Give the lock screen a moment to engage before suspending, otherwise the
    # desktop may briefly be visible on resume.
    sleep 1

    log "suspending the laptop"
    if ! systemctl suspend; then
        log "ERROR: failed to suspend"
        exit 1
    fi
}

main "$@"
