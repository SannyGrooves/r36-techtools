#!/bin/bash
# captures.sh — Captures & analysis (app-spec.md §4, feature-menu.md §3).
# Pull Marauder SPIFFS captures off the board over serial, then crack/inspect
# them offline on the R36S with hcxtools + aircrack-ng/hashcat.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/aio-commander.conf" 2>/dev/null
. "$HERE/aio-ui.sh"
PORT="${AIO_PORT:-/dev/ttyACM0}"
export AIO_BAUD MARAUDER_PROMPT
CAP_DIR="${CAPTURE_DIR:-/home/ark/aio-captures}"
WORDLIST="${WORDLIST:-/home/ark/wordlists/rockyou.txt}"
OUT=/tmp/aio-out.txt
mkdir -p "$CAP_DIR"

pull_capture() {
    : > "$OUT"
    # List what's on the board's SPIFFS, then pull. Exact no-SD list/export
    # command is a VERIFY item (r36-aioboard-features.md §6.1); `ls`/`read` are
    # the placeholder verbs — confirm against the Marauder Command Index.
    {
        echo "Listing board captures..."
        python3 -I "$HERE/aio-cmd.py" "$PORT" ls          # VERIFY list verb
        echo
        echo "Pulling to $CAP_DIR ..."
        # VERIFY the real SPIFFS->serial export command. Placeholder: `read <file>`
        # streaming base64/hex over the CLI. Until verified this just records intent.
        echo "(export command not yet verified — see r36-aioboard-features.md §6.1)"
    } >> "$OUT" 2>&1
    ui_show_result "$OUT" "Pull captures"
}

crack_last() {
    : > "$OUT"
    local pcap hash
    pcap=$(ls -t "$CAP_DIR"/*.pcap "$CAP_DIR"/*.pcapng 2>/dev/null | head -n1)
    if [ -z "$pcap" ]; then
        echo "No capture found in $CAP_DIR. Pull one from the board first." > "$OUT"
        ui_show_result "$OUT" "Crack last capture"
        return
    fi
    ui_authorised_gate || return 0
    {
        echo "Capture: $pcap"
        echo "Note: the A35 CPU is slow for real cracking. For a serious audit,"
        echo "copy the converted file to a PC/GPU instead of waiting here."
        echo
        hash="${pcap%.*}.hc22000"
        if command -v hcxpcapngtool >/dev/null 2>&1; then
            echo "Converting with hcxpcapngtool..."
            hcxpcapngtool -o "$hash" "$pcap"
        else
            echo "hcxpcapngtool not installed (sudo apt install hcxtools)."
        fi
        echo
        if command -v aircrack-ng >/dev/null 2>&1; then
            echo "Running aircrack-ng against $WORDLIST ..."
            if [ -f "$WORDLIST" ]; then
                aircrack-ng -w "$WORDLIST" "$pcap"
            else
                echo "Wordlist not found: $WORDLIST (set WORDLIST in the config)."
            fi
        else
            echo "aircrack-ng not installed."
        fi
    } >> "$OUT" 2>&1
    ui_show_result "$OUT" "Crack last capture"
}

open_folder() {
    dialog --backtitle "AIO Commander" --title "Captures folder" \
        --msgbox "Captures are stored in:\n\n  $CAP_DIR\n\nOpen it in the Deck's Files app, or inspect with tshark." \
        11 54 > "$CURR_TTY" 2>&1
}

while true; do
    CH=$(dialog --output-fd 1 --clear --backtitle "AIO Commander" \
        --title "Captures & analysis" --cancel-label "Back" \
        --menu "Board on $PORT" 14 58 4 \
        1 "Pull captures from the board" \
        2 "Crack / inspect last capture (offline)" \
        3 "Open captures folder ($CAP_DIR)" \
        2> "$CURR_TTY")
    case "$CH" in
        1) pull_capture ;;
        2) crack_last ;;
        3) open_folder ;;
        *) break ;;
    esac
done
