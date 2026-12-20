#!/bin/bash
# aio-ui.sh — shared helpers for the AIO Commander menu scripts.
# Source this; do not run it. Expects CURR_TTY, HERE, PORT, config already set.
#
# Console/gptokeyb setup follows the stock dArkOS Options scripts exactly
# (architecture.md §5).

CURR_TTY="${CURR_TTY:-/dev/tty1}"

ui_console_setup() {
    sudo chmod 666 "$CURR_TTY" 2>/dev/null
    printf "\033c\e[?25l" > "$CURR_TTY"
    export TERM=linux
    export XDG_RUNTIME_DIR="/run/user/$(id -u)"
    # big console font on the 720x720 Ultra panel
    setfont /usr/share/consolefonts/Lat7-TerminusBold22x11.psf.gz 2>/dev/null
}

ui_console_restore() {
    printf "\033c\e[?25h" > "$CURR_TTY"
    setfont /usr/share/consolefonts/Lat7-Terminus20x10.psf.gz 2>/dev/null
}

ui_gptokeyb_start() {
    [ -e /dev/uinput ] && sudo chmod 666 /dev/uinput 2>/dev/null
    export SDL_GAMECONTROLLERCONFIG_FILE=/opt/inttools/gamecontrollerdb.txt
    if command -v /opt/inttools/gptokeyb >/dev/null 2>&1; then
        pkill -f 'gptokeyb -1 AIO Commander.sh' 2>/dev/null || true
        /opt/inttools/gptokeyb -1 "AIO Commander.sh" -c /opt/inttools/keys.gptk \
            >/dev/null 2>&1 &
    fi
}

ui_gptokeyb_stop() {
    pkill -f 'gptokeyb -1 AIO Commander.sh' 2>/dev/null || true
}

# ui_authorised_gate — the one confirmation before any live-radio action
# (app-spec.md §3.1). Returns 0 only if the user confirms authorisation.
ui_authorised_gate() {
    dialog --output-fd 1 --backtitle "AIO Commander" \
        --title "Authorised use only" \
        --defaultno \
        --yes-label "I own / am authorised" --no-label "Cancel" \
        --yesno "This sends or captures live radio traffic (deauth / beacon / handshake).\n\nUse it ONLY against your own network, or one you have explicit written permission to test. Unauthorised use is illegal in most places (r36-kali-tools.md §9)." \
        13 60 > "$CURR_TTY" 2>&1
}

# ui_show_result — show a command's captured output in a scrollable box.
ui_show_result() {   # $1 = file, $2 = title
    local f="$1" t="${2:-Result}"
    [ -s "$f" ] || { echo "(no output)" > "$f"; }
    dialog --backtitle "AIO Commander" --title "$t" \
        --textbox "$f" 20 64 > "$CURR_TTY" 2>&1
}

# ui_switch_reminder — remind the user to set the function switch.
ui_switch_reminder() {   # $1 = radio name/colour
    dialog --backtitle "AIO Commander" --title "Function switch" \
        --msgbox "Set the board's function switch to ${1}.\n\nThe three radios share one USB bus — only the selected one faces the port." \
        9 54 > "$CURR_TTY" 2>&1
}

# ui_launch_deck — hand off to the NZEUS Deck if ported, else the interim
# message (app-spec.md §1, architecture.md#fallback-without-the-deck). If the
# Deck is real this execs and does not return.
ui_launch_deck() {
    if [ -n "${DECK_CMD:-}" ] && [ -x "${DECK_CMD%% *}" ]; then
        ui_gptokeyb_stop 2>/dev/null || true
        ui_console_restore 2>/dev/null || true
        exec $DECK_CMD
    fi
    dialog --backtitle "AIO Commander" --title "NZEUS Deck apps" \
        --msgbox "The NZEUS Deck is not ported yet, so the standard apps aren't available here.\n\nOnce Part A lands, set DECK_CMD in aio-commander.conf and this entry opens the Deck." \
        12 56 > "$CURR_TTY" 2>&1
    return 0
}
