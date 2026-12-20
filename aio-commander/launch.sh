#!/bin/bash
# launch.sh — AIO Commander launcher (architecture.md §2, development.md P2).
#
# Owns the lifecycle: set up the console, run the detector, branch to a mode,
# and loop while the chosen mode asks to restart (exit 42). On "nothing found"
# hand off to the NZEUS Deck; on "ambiguous" show the 3-choice dialog
# (app-spec.md §2.3); on "found" open the complete menu.
[ "$(id -u)" -eq 0 ] || exec sudo -- "$0" "$@"   # run as root, like the stock Options scripts
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/aio-commander.conf" 2>/dev/null
. "$HERE/aio-ui.sh"
export HOME=/home/ark
export AIO_BAUD MARAUDER_PROMPT
CURR_TTY=/dev/tty1

ui_console_setup
ui_gptokeyb_start
cleanup() { ui_gptokeyb_stop; ui_console_restore; }
trap cleanup EXIT SIGINT SIGTERM

# ambiguous_dialog — a device answered, but not as Marauder (app-spec.md §2.3).
ambiguous_dialog() {   # $1 = candidate port
    local port="$1" choice
    choice=$(dialog --output-fd 1 --backtitle "AIO Commander" \
        --title "AIO board not responding as Marauder" \
        --cancel-label "NZEUS Deck" \
        --menu "Found a device on $port, but it didn't answer the way Marauder does.\nCheck the function switch is on WiFi (green LED)." \
        13 58 2 \
        retry    "Re-run the detection" \
        terminal "Open a raw serial terminal (picocom)" \
        2> "$CURR_TTY")
    case "$choice" in
        retry)    return 42 ;;                               # ask the loop to re-detect
        terminal) picocom -b "${AIO_BAUD:-115200}" "$port" > "$CURR_TTY" 2>&1; return 42 ;;
        *)        ui_launch_deck; return 0 ;;                # Deck (or cancel)
    esac
}

while true; do
    PORT_FOUND="$("$HERE/aio-detect.sh")"; rc=$?
    case "$rc" in
        0)   # board present and answering → the complete menu
             # (aio-commander.sh runs its own gptokeyb; stop ours while it does)
            ui_gptokeyb_stop
            AIO_PORT="${PORT_FOUND:-${AIO_PORT:-/dev/ttyACM0}}" "$HERE/aio-commander.sh"; rc=$?
            ui_gptokeyb_start ;;
        2)   # device present, ambiguous → the 3-choice dialog
            ambiguous_dialog "${PORT_FOUND:-${AIO_PORT:-/dev/ttyACM0}}"; rc=$? ;;
        *)   # nothing found → the Deck (or interim message)
            ui_launch_deck; rc=$? ;;
    esac
    [ "$rc" = 42 ] || break          # 42 = restart the app / re-detect
done
