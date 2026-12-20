#!/bin/bash
# settings.sh — Settings / About (feature-menu.md §5).
# Edits aio-commander.conf values and shows the About / authorised-use notice.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
CONF="$HERE/aio-commander.conf"
. "$CONF" 2>/dev/null
. "$HERE/aio-ui.sh"

# set_conf KEY VALUE — replace or append KEY=VALUE in the config file.
set_conf() {
    local key="$1" val="$2"
    if grep -qE "^${key}=" "$CONF" 2>/dev/null; then
        sudo sed -i "s|^${key}=.*|${key}=${val}|" "$CONF"
    else
        echo "${key}=${val}" | sudo tee -a "$CONF" >/dev/null
    fi
}

edit_port() {
    local v
    v=$(dialog --output-fd 1 --backtitle "AIO Commander" \
        --inputbox "Serial port (e.g. /dev/ttyACM0 or /dev/ttyUSB0):" \
        9 54 "${AIO_PORT:-/dev/ttyACM0}" 2> "$CURR_TTY") || return
    [ -n "$v" ] && set_conf AIO_PORT "$v" && AIO_PORT="$v"
}

edit_baud() {
    local v
    v=$(dialog --output-fd 1 --backtitle "AIO Commander" \
        --inputbox "Baud rate:" 9 40 "${AIO_BAUD:-115200}" 2> "$CURR_TTY") || return
    [ -n "$v" ] && set_conf AIO_BAUD "$v" && AIO_BAUD="$v"
}

edit_detect() {
    local v
    v=$(dialog --output-fd 1 --backtitle "AIO Commander" \
        --menu "Detection mode:" 13 52 4 \
        node        "any serial node present" \
        id          "a node with the Espressif VID (303a)" \
        marauder    "id + a Marauder handshake" \
        id+marauder "the full 2-stage check (default)" \
        2> "$CURR_TTY") || return
    [ -n "$v" ] && set_conf AIO_DETECT "$v" && AIO_DETECT="$v"
}

about() {
    dialog --backtitle "AIO Commander" --title "About AIO Commander" \
        --msgbox "AIO Commander — an EmulationStation Port for the R36 Ultra (dArkOSRE-R36).\n\nDetects an AIO V1.4 board (ESP32-S2 / Marauder) on the USB-C OTG port and opens a complete Wi-Fi tooling menu; with no board it hands off to the NZEUS Deck.\n\nAUTHORISED USE ONLY. The radio tools are for your own equipment or explicitly authorised tests (r36-kali-tools.md §9).\n\nDesign stage — nothing verified on hardware; items marked VERIFY need a check on the device." \
        18 60 > "$CURR_TTY" 2>&1
}

while true; do
    CH=$(dialog --output-fd 1 --clear --backtitle "AIO Commander" \
        --title "Settings / About" --cancel-label "Back" \
        --menu "Config: $CONF" 14 56 5 \
        1 "Serial port   (${AIO_PORT:-/dev/ttyACM0})" \
        2 "Baud rate     (${AIO_BAUD:-115200})" \
        3 "Detection mode (${AIO_DETECT:-id+marauder})" \
        4 "About / authorised-use notice" \
        2> "$CURR_TTY")
    case "$CH" in
        1) edit_port ;;
        2) edit_baud ;;
        3) edit_detect ;;
        4) about ;;
        *) break ;;
    esac
done
