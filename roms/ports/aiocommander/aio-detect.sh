#!/bin/bash
# aio-detect.sh — is the AIO V1.4 board on the OTG port? exit 0 = yes.
#
# Two stages (app-spec.md §2), because an Espressif USB-serial device alone
# doesn't prove it is *this* board (an ESP32-S3 probe shares the 303a VID):
#   stage 1 — a /dev/ttyACM*|ttyUSB* node whose USB vendor id is 303a
#   stage 2 — that port answers like Marauder
#
# Prints the candidate port on stdout when found. Keep this fast and
# side-effect-free: it runs at every launch.
#
# Exit:  0 = AIO board present (and, in id+marauder mode, answering)
#        2 = a serial device is present but does NOT answer as Marauder (ambiguous)
#        1 = nothing found
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/aio-commander.conf" 2>/dev/null

PORT="${AIO_PORT:-/dev/ttyACM0}"
VID="${AIO_USB_VID:-303a}"
MODE="${AIO_DETECT:-id+marauder}"

# --- stage 1: find an Espressif serial node, newest candidate first ---------
# Prefer the configured $PORT if it matches; otherwise walk every node.
vid_of() {   # $1 = /dev/ttyXXX -> prints its USB vendor id, or nothing
    local dev="$1" syspath
    syspath=$(udevadm info -q path -n "$dev" 2>/dev/null) || return 1
    udevadm info -p "/sys$syspath" --query=property 2>/dev/null \
        | grep -oP '^ID_VENDOR_ID=\K\w+' | head -n1
}

find_node() {        # prints the first matching node, or nothing
    local dev want_id="$1"
    local list=()
    [ -e "$PORT" ] && list+=("$PORT")
    for dev in /dev/ttyACM* /dev/ttyUSB*; do
        [ -e "$dev" ] || continue
        [ "$dev" = "$PORT" ] && continue
        list+=("$dev")
    done
    for dev in "${list[@]:-}"; do
        [ -e "$dev" ] || continue
        if [ "$want_id" = "any" ]; then
            echo "$dev"; return 0
        fi
        # id mode: require the Espressif VID. Fall back to `lsusb | grep` if the
        # udev walk yields nothing (device-tree layout varies — app-spec.md §2.1).
        if [ "$(vid_of "$dev")" = "$VID" ]; then echo "$dev"; return 0; fi
    done
    # udev gave us nothing conclusive: if lsusb shows the VID at all, accept the
    # first node as the candidate for stage 2 to confirm.
    if lsusb 2>/dev/null | grep -qi "$VID"; then
        for dev in "$PORT" /dev/ttyACM* /dev/ttyUSB*; do
            [ -e "$dev" ] && { echo "$dev"; return 0; }
        done
    fi
    return 1
}

# --- stage 2: Marauder handshake -------------------------------------------
answers_marauder() {   # $1 = port -> 0 MARAUDER / 2 UNKNOWN / 1 NONE
    command -v python3 >/dev/null 2>&1 || return 2   # can't probe -> treat as unknown
    local out
    out=$(python3 -I "$HERE/aio-probe.py" "$1" "${AIO_BAUD:-115200}" \
                  "${MARAUDER_PROBE_CMD:-help}" 2>/dev/null)
    case "$out" in
        MARAUDER) return 0 ;;
        UNKNOWN)  return 2 ;;
        *)        return 1 ;;
    esac
}

case "$MODE" in
    node)
        node=$(find_node any) || exit 1
        echo "$node"; exit 0 ;;
    id)
        node=$(find_node "$VID") || exit 1
        echo "$node"; exit 0 ;;
    marauder|id+marauder)
        node=$(find_node "$VID") || exit 1
        answers_marauder "$node"; rc=$?
        echo "$node"
        [ "$rc" -eq 0 ] && exit 0      # answered as Marauder
        [ "$rc" -eq 2 ] && exit 2      # device present, didn't answer -> ambiguous (§2.3)
        exit 2 ;;                       # couldn't probe but node exists -> ambiguous, not silent
    *)
        node=$(find_node "$VID") || exit 1
        echo "$node"; exit 0 ;;
esac
