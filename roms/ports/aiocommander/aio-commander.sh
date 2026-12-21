#!/bin/bash
# aio-commander.sh — the complete menu when the AIO board is present.
# dialog + gptokeyb, driving Marauder over serial (development.md P3).
# The menu tree is app-spec.md §3 (Recon / Sniffers / Attacks / Wardrive /
# Captures / Sub-GHz / 2.4 GHz / Device), cross-checked with feature-menu.md.
[ "$(id -u)" -eq 0 ] || exec sudo -- "$0" "$@"   # run as root, like stock Options scripts
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/aio-commander.conf" 2>/dev/null
. "$HERE/aio-ui.sh"
PORT="${AIO_PORT:-/dev/ttyACM0}"
export AIO_BAUD MARAUDER_PROMPT
OUT=/tmp/aio-out.txt

ui_console_setup
ui_gptokeyb_start
cleanup() { ui_gptokeyb_stop; ui_console_restore; }
trap cleanup EXIT SIGINT SIGTERM

# run — send a Marauder CLI command, capture the reply, show it.
run() {   # $@ = command words
    : > "$OUT"
    python3 -I "$HERE/aio-cmd.py" "$PORT" "$@" > "$OUT" 2>&1
    ui_show_result "$OUT" "$* "
}

# run_gated — authorised-use gate (§3.1) before a live-radio command.
run_gated() {
    ui_authorised_gate || return 0        # Cancel: nothing sent
    run "$@"
}

disabled_msg() {   # $1 = text
    dialog --backtitle "AIO Commander" --title "Needs custom firmware" \
        --msgbox "$1" 11 58 > "$CURR_TTY" 2>&1
}

# ---- sub-menus ------------------------------------------------------------
menu_recon() {
    ui_switch_reminder "WiFi (green LED)"
    while true; do
        CH=$(dialog --output-fd 1 --clear --backtitle "AIO Commander" \
            --title "Recon" --cancel-label "Back" \
            --menu "Board on $PORT" 14 56 5 \
            1 "Scan access points   (scanap)" \
            2 "Scan stations        (scansta)" \
            3 "Channel / signal view" \
            2> "$CURR_TTY")
        case "$CH" in
            1) run scanap ;;                 # VERIFY exact Marauder verb
            2) run scansta ;;                # VERIFY
            3) run channel ;;                # VERIFY whatever the recon build exposes
            *) break ;;
        esac
    done
}

menu_sniffers() {
    while true; do
        CH=$(dialog --output-fd 1 --clear --backtitle "AIO Commander" \
            --title "Sniffers" --cancel-label "Back" \
            --menu "Streams to the R36S. PMKID/handshake capture is gated." 15 60 5 \
            1 "Beacon sniffer       (sniffbeacon)" \
            2 "Probe sniffer        (sniffprobe)" \
            3 "Deauth sniffer       (sniffdeauth)" \
            4 "PMKID / handshake capture (your own AP)" \
            2> "$CURR_TTY")
        case "$CH" in
            1) run sniffbeacon ;;            # VERIFY
            2) run sniffprobe ;;             # VERIFY
            3) run sniffdeauth ;;            # VERIFY
            4) run_gated sniffpmkid ;;       # VERIFY (sniffpmkid/sniffeapol); §4 crack workflow
            *) break ;;
        esac
    done
}

menu_attacks() {
    while true; do
        CH=$(dialog --output-fd 1 --clear --backtitle "AIO Commander" \
            --title "Attacks — authorised use only" --cancel-label "Back" \
            --menu "Each item confirms authorisation first (§3.1)." 14 58 4 \
            1 "Deauthenticate   (attack -t deauth)" \
            2 "Beacon spam      (attack -t beacon)" \
            3 "Rogue AP / evil portal" \
            2> "$CURR_TTY")
        case "$CH" in
            1) run_gated attack -t deauth ;;   # VERIFY verb/flags
            2) run_gated attack -t beacon ;;   # VERIFY
            3) run_gated attack -t rickroll ;; # VERIFY portal command name/availability
            *) break ;;
        esac
    done
}

menu_captures() { "$HERE/captures.sh"; }
menu_settings() { "$HERE/settings.sh"; }
menu_install()  { "$HERE/install-deps.sh"; }

menu_device() {
    while true; do
        CH=$(dialog --output-fd 1 --clear --backtitle "AIO Commander" \
            --title "Device" --cancel-label "Back" \
            --menu "Board on $PORT" 14 56 5 \
            1 "Status / firmware version" \
            2 "Raw Marauder console (picocom)" \
            3 "Board info / re-detect" \
            4 "Reboot board" \
            2> "$CURR_TTY")
        case "$CH" in
            1) run status ;;                 # VERIFY the status/about verb
            2) picocom -b "${AIO_BAUD:-115200}" "$PORT" > "$CURR_TTY" 2>&1 ;;
            3) : > "$OUT"
               { echo "Port:    $PORT"
                 echo "Baud:    ${AIO_BAUD:-115200}"
                 echo "USB id:  ${AIO_USB_ID:-303a:????}"
                 echo "Detect:  ${AIO_DETECT:-id+marauder}"
                 echo
                 echo "Set the function switch to the radio you want (WiFi=green)."
                 echo "Re-detect:"
                 "$HERE/aio-detect.sh" >/dev/null 2>&1 && echo "  board present, answering." \
                    || echo "  not answering as Marauder — check the switch / cable."
               } >> "$OUT" 2>&1
               ui_show_result "$OUT" "Board info" ;;
            4) ui_authorised_gate && run reboot ;;   # VERIFY reboot verb
            *) break ;;
        esac
    done
}

# ---- top-level menu -------------------------------------------------------
while true; do
    CH=$(dialog --output-fd 1 --clear --backtitle "AIO Commander" \
        --title "AIO Commander — complete menu" --cancel-label "Exit" \
        --menu "Board on $PORT   ·   authorised use only" 20 60 12 \
        1 "Recon              (scan APs / stations)" \
        2 "Sniffers           (beacon / probe / deauth / PMKID)" \
        3 "Attacks            (deauth / beacon / portal)" \
        4 "Wardrive           (no GPS on this board)" \
        5 "Captures & analysis (pull / crack)" \
        6 "Sub-GHz (CC1101)   — needs custom firmware" \
        7 "2.4 GHz (NRF24)    — needs custom firmware" \
        8 "Device             (status / raw terminal / reboot)" \
        9 "NZEUS Deck apps    →" \
        I "Install all packages / tools  (over Wi-Fi)" \
        S "Settings / About" \
        Q "Exit to EmulationStation" \
        2> "$CURR_TTY")
    case "$CH" in
        1) menu_recon ;;
        2) menu_sniffers ;;
        3) menu_attacks ;;
        4) dialog --backtitle "AIO Commander" --title "Wardrive" \
              --msgbox "No GPS is fitted on this board, so wardrive logging would be location-less. Marauder can log APs while moving, but without coordinates. Left out to avoid running blind." \
              11 56 > "$CURR_TTY" 2>&1 ;;
        5) menu_captures ;;
        6) disabled_msg "Sub-GHz (CC1101, blue LED): Marauder does not drive this chip. It needs custom / other ESP32-S2 firmware — see development-aioboard.md §8." ;;
        7) disabled_msg "2.4 GHz (NRF24, red LED): needs custom firmware — see development-aioboard.md §9. Observation only even once built; 2.4 GHz jamming is illegal in most places." ;;
        8) menu_device ;;
        9) ui_launch_deck ;;                  # launch the Deck (or interim message)
        I) menu_install ;;                    # install all apt/pip deps over Wi-Fi
        S) menu_settings ;;
        Q|"") break ;;
    esac
done
exit 0
