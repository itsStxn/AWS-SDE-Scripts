#!/usr/bin/env bash
#
# snapshot.sh
#
# Takes a single picture with a camera and saves it to pics/ next to this
# script, named after the capture time (YYYY-MM-DD_HH-MM-SS.mmm.jpg).
# Prints the path of the saved picture on stdout.
#
# Camera selection (first match wins):
#   1. CAMERA_DEVICE, if set.
#   2. An external (plugged-in USB) colour camera.
#   3. The built-in colour camera.
# Infrared and metadata-only video nodes are never picked automatically.
#
# Usage:
#   snapshot.sh           take a picture
#   snapshot.sh --list    show detected cameras and which one would be used
#
# Environment overrides:
#   CAMERA_DEVICE      video device to use, skipping auto-detection
#   CAMERA_RESOLUTION  preferred capture size, WxH (default 1280x720); if the
#                      camera doesn't list it, the camera's default is used
#   CAMERA_WARMUP      frames to discard first (default 15) so auto-exposure
#                      and white balance can settle; otherwise the first frame
#                      is often dark or tinted.

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Shared logging (daily files in logs/, auto-cleanup). Fall back to stderr.
# shellcheck source=log.sh
if ! source "${SCRIPT_DIR}/log.sh" 2>/dev/null; then
    log() { printf '%s snapshot: %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*" >&2; }
    log "WARNING: log.sh not found; logging to stderr only"
fi

PICS_DIR="${SCRIPT_DIR}/pics"
CAMERA_DEVICE="${CAMERA_DEVICE:-}"
CAMERA_RESOLUTION="${CAMERA_RESOLUTION:-1280x720}"
CAMERA_WARMUP="${CAMERA_WARMUP:-15}"

# Prints the capture formats a device advertises, one per line, e.g.
#   Compressed:       mjpeg :          Motion-JPEG : 640x480 1280x720
# Prints nothing for nodes that can't capture video (e.g. UVC metadata nodes).
list_formats() {
    ffmpeg -hide_banner -nostdin -f v4l2 -list_formats all -i "$1" 2>&1 \
        | grep -E '(Compressed|Raw) *:' \
        | sed 's/^\[[^]]*\] *//'
}

# Pixel format names (2nd ':' field) of a format listing.
format_names() {
    awk -F':' '{ gsub(/ /, "", $2); print $2 }'
}

# True if the device can capture colour video. Rejects metadata nodes (no
# formats) and IR sensors (greyscale formats only).
is_color_camera() {
    format_names <<<"$(list_formats "$1")" | grep -qvE '^(gray|$)'
}

# True if the device is a plugged-in USB camera. The kernel marks USB ports
# wired to built-in devices as "fixed"; external ports report "removable", and
# ports on hubs or without firmware info report "unknown". Non-USB cameras
# (e.g. MIPI sensors) are always built-in.
is_external() {
    local sys usb
    sys="/sys/class/video4linux/$(basename "$(readlink -f "$1")")/device"
    [[ "$(basename "$(readlink -f "${sys}/subsystem")")" == "usb" ]] || return 1
    usb="$(dirname "$(readlink -f "$sys")")"
    [[ "$(cat "${usb}/removable" 2>/dev/null || echo unknown)" != "fixed" ]]
}

camera_name() {
    cat "/sys/class/video4linux/$(basename "$(readlink -f "$1")")/name" 2>/dev/null || echo "unknown"
}

# All /dev/videoN nodes, in numeric order.
video_devices() {
    local d
    for d in /dev/video*; do
        [[ -c "$d" ]] && printf '%s\n' "$d"
    done | sort -V
}

# Prints the device to use, following the selection order in the header.
pick_camera() {
    if [[ -n "$CAMERA_DEVICE" ]]; then
        printf '%s\n' "$CAMERA_DEVICE"
        return 0
    fi
    local d builtin=""
    while read -r d; do
        is_color_camera "$d" || continue
        if is_external "$d"; then
            printf '%s\n' "$d"
            return 0
        fi
        [[ -z "$builtin" ]] && builtin="$d"
    done < <(video_devices)
    [[ -n "$builtin" ]] || return 1
    printf '%s\n' "$builtin"
}

list_cameras() {
    local d kind selected
    selected="$(pick_camera)"
    while read -r d; do
        if ! is_color_camera "$d"; then
            kind="not used (IR or metadata)"
        elif is_external "$d"; then
            kind="external"
        else
            kind="built-in"
        fi
        printf '%s %-12s %-26s %s\n' \
            "$([[ "$d" == "$selected" ]] && echo '*' || echo ' ')" \
            "$d" "$kind" "$(camera_name "$d")"
    done < <(video_devices)
    if [[ -n "$CAMERA_DEVICE" ]]; then
        echo "* = CAMERA_DEVICE=${CAMERA_DEVICE}"
    else
        echo "* = camera that will be used"
    fi
}

capture() {
    local device="$1" out="$2" formats
    local -a input_opts=()

    formats="$(list_formats "$device")"
    # MJPEG gives full resolutions at a good frame rate; fall back to whatever
    # the camera offers if it doesn't support it.
    if format_names <<<"$formats" | grep -qx mjpeg; then
        input_opts+=(-input_format mjpeg)
        formats="$(grep -E ': *mjpeg *:' <<<"$formats")"
    fi
    # Only request the resolution if the camera lists it (or lists a range we
    # can't parse, in which case ffmpeg negotiates the closest size).
    if grep -qE "[[:space:]]${CAMERA_RESOLUTION}([[:space:]]|$)|\{" <<<"$formats"; then
        input_opts+=(-video_size "$CAMERA_RESOLUTION")
    else
        log "camera doesn't list ${CAMERA_RESOLUTION}; using its default size"
    fi

    # The grep drops harmless warnings some cameras' MJPEG streams trigger,
    # while keeping real errors visible.
    ffmpeg -hide_banner -loglevel error -nostdin -y \
        -f v4l2 "${input_opts[@]}" -i "$device" \
        -vf "select=gte(n\,${CAMERA_WARMUP})" -fps_mode passthrough \
        -frames:v 1 -q:v 2 \
        "$out" \
        2> >(grep -vE 'unable to decode APP fields|Last message repeated' >&2)
}

main() {
    if ! command -v ffmpeg >/dev/null 2>&1; then
        log "ERROR: ffmpeg not installed (sudo apt install ffmpeg)"
        exit 1
    fi

    case "${1:-}" in
        --list) list_cameras; exit 0 ;;
        "") ;;
        *) echo "usage: $(basename "$0") [--list]" >&2; exit 2 ;;
    esac

    local device
    if ! device="$(pick_camera)"; then
        log "ERROR: no colour camera found"
        exit 1
    fi
    if [[ ! -c "$device" ]]; then
        log "ERROR: camera device ${device} not found"
        exit 1
    fi
    if ! mkdir -p "$PICS_DIR"; then
        log "ERROR: cannot create ${PICS_DIR}"
        exit 1
    fi

    # Milliseconds keep names unique when called more than once per second;
    # no colons so the names are safe on any filesystem.
    local out
    out="${PICS_DIR}/$(date '+%Y-%m-%d_%H-%M-%S.%3N').jpg"

    log "capturing from ${device} ($(camera_name "$device"))"
    # Write to a temp file and rename, so a failed capture never leaves a
    # partial/empty picture behind.
    if ! capture "$device" "${out}.part.jpg"; then
        rm -f -- "${out}.part.jpg"
        log "ERROR: capture failed (camera in use by another app?)"
        exit 1
    fi
    mv -- "${out}.part.jpg" "$out"

    log "saved ${out}"
    printf '%s\n' "$out"
}

main "$@"
