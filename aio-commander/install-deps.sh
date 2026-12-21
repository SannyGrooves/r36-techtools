#!/bin/bash
# install-deps.sh — install every package/tool the AIO Commander menu needs.
#
# Why this exists: a fresh dArkOS build is missing the serial + Wi-Fi-crack
# packages the menu drives, so every radio tool fails with
# "pyserial is not installed" and the capture/crack steps report missing
# hcxtools / aircrack-ng. This installs them in one go, over the R36 console's
# own Wi-Fi.
#
# The Wi-Fi catch (architecture.md §2.5 / app-spec.md §1): freeing the OTG port
# for the AIO board turns the console's internal Wi-Fi OFF. So to download
# packages this re-enables console Wi-Fi first — which reclaims the shared USB
# bus and DROPS the board. That's fine for a one-off install: run this, let it
# finish, then re-plug the board (and re-run Wifi Toggle > "Disable Wi-Fi &
# Detect Usb Media" if you want the board back).
#
# Runs as root, like the other menu scripts. Sources aio-ui.sh for the dialog
# helpers; the caller (aio-commander.sh) already owns the console + gptokeyb.
[ "$(id -u)" -eq 0 ] || exec sudo -- "$0" "$@"
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/aio-commander.conf" 2>/dev/null
. "$HERE/aio-ui.sh"
CURR_TTY="${CURR_TTY:-/dev/tty1}"
LOG=/tmp/aio-install.log

export DEBIAN_FRONTEND=noninteractive

# --- what the menu needs ---------------------------------------------------
# apt packages. Order: UI + detection first, then serial, then the offline
# crack/analysis chain. tshark pulls wireshark-common (preseeded below so it
# doesn't stop for a debconf question).
APT_PKGS=(dialog python3 python3-serial picocom usbutils \
          hcxtools aircrack-ng hashcat tshark)

# pip-only (no reliable apt package across every dArkOS build).
PIP_PKGS=(esptool)

# Verify table: "binary-or-python-module|human label|how to get it".
# A python module is checked as "py:serial".
VERIFY=(
    "dialog|dialog menus|dialog"
    "py:serial|pyserial (all radio tools)|python3-serial"
    "picocom|raw serial terminal|picocom"
    "lsusb|USB detection|usbutils"
    "udevadm|USB detection|udev (base)"
    "hcxpcapngtool|capture convert|hcxtools"
    "aircrack-ng|offline WPA crack|aircrack-ng"
    "hashcat|offline crack (GPU/CPU)|hashcat"
    "tshark|pcap analysis|tshark"
    "esptool.py esptool|flash the board|esptool (pip)"
)

# --- network ---------------------------------------------------------------
net_ready() {   # 0 if we can reach the Debian mirrors
    getent hosts deb.debian.org >/dev/null 2>&1 && return 0
    ping -c1 -W2 deb.debian.org >/dev/null 2>&1
}

ensure_net() {   # try to bring console Wi-Fi up; return 0 once online
    net_ready && return 0
    {
        echo "No network. Re-enabling console Wi-Fi for the install..."
        echo "(this reclaims the USB bus and drops the AIO board — re-plug it"
        echo " after the install finishes.)"
        rfkill unblock wifi 2>/dev/null || true
        nmcli radio wifi on 2>/dev/null || true
        # Nudge a rescan / auto-connect to any saved network.
        nmcli device wifi rescan 2>/dev/null || true
    } >> "$LOG" 2>&1
    # Wait up to ~30s for NetworkManager to auto-connect a known network.
    local i
    for i in $(seq 1 15); do
        net_ready && return 0
        sleep 2
    done
    net_ready
}

# --- install ---------------------------------------------------------------
do_install() {
    {
        echo "=== AIO Commander — install all packages/tools ==="
        date
        echo

        if ! ensure_net; then
            echo
            echo "!! Still offline. Connect the R36 to Wi-Fi first:"
            echo "   - Wifi Toggle > \"Enable Wi-Fi\", or the Deck's Wi-Fi app,"
            echo "     then pick your network."
            echo "   Re-run this option once you're online."
            echo
            echo "DONE (nothing installed)."
            return 1
        fi
        echo "Network OK."
        echo

        # tshark asks whether non-root users may capture; answer no, unattended.
        echo "wireshark-common wireshark-common/install-setuid boolean false" \
            | debconf-set-selections 2>/dev/null || true

        echo "--- apt-get update ---"
        apt-get update -y

        echo
        echo "--- installing: ${APT_PKGS[*]} ---"
        apt-get install -y --no-install-recommends "${APT_PKGS[@]}"

        echo
        for p in "${PIP_PKGS[@]}"; do
            echo "--- pip install $p ---"
            if command -v pip3 >/dev/null 2>&1; then
                pip3 install --break-system-packages "$p" 2>/dev/null \
                    || pip3 install "$p" \
                    || echo "(pip install $p failed — install it manually if you need flashing)"
            else
                echo "pip3 not present; skipping $p (apt installs the rest)."
            fi
        done

        echo
        echo "DONE."
    } >> "$LOG" 2>&1
    return 0
}

# --- verify ----------------------------------------------------------------
have() {   # one or more space-separated "binary" / "py:module" alternatives; 0 if any present
    local tok
    for tok in $1; do
        case "$tok" in
            py:*) python3 -c "import ${tok#py:}" >/dev/null 2>&1 && return 0 ;;
            *)    command -v "$tok" >/dev/null 2>&1 && return 0 ;;
        esac
    done
    return 1
}

write_summary() {   # appends a pass/fail table to $LOG
    local row key label pkg missing=0
    {
        echo
        echo "=== Result ==="
        for row in "${VERIFY[@]}"; do
            IFS='|' read -r key label pkg <<< "$row"
            if have "$key"; then
                printf '  [ OK ]  %s\n' "$label"
            else
                printf '  [MISS]  %s  (%s)\n' "$label" "$pkg"
                missing=$((missing + 1))
            fi
        done
        echo
        if [ "$missing" -eq 0 ]; then
            echo "All menu dependencies are installed. The radio tools should"
            echo "work now — re-plug the AIO board and relaunch."
        else
            echo "$missing item(s) still missing. Check the log above for the"
            echo "apt/pip error, or install them by hand."
        fi
    } >> "$LOG"
}

# --- run -------------------------------------------------------------------
main() {
    dialog --output-fd 1 --backtitle "AIO Commander" \
        --title "Install all packages / tools" \
        --yes-label "Install" --no-label "Cancel" \
        --yesno "This installs everything the menu needs (pyserial, dialog, picocom, hcxtools, aircrack-ng, hashcat, tshark, esptool) over the console's Wi-Fi.\n\nConsole Wi-Fi will be turned on, which reclaims the USB bus and DROPS the AIO board. Re-plug the board after the install.\n\nProceed?" \
        15 62 > "$CURR_TTY" 2>&1 || return 0

    # Live progress: stream the install log into a programbox. Truncate the log
    # first so tail -f shows this run from the top.
    : > "$LOG"
    ( do_install; write_summary; echo; echo "Press A / Enter to close." ) &
    local pid=$!
    # programbox follows the log as it grows; the background job writes to it.
    tail -f --pid="$pid" -n +1 "$LOG" 2>/dev/null \
        | dialog --backtitle "AIO Commander" \
                 --title "Installing (over Wi-Fi)" \
                 --programbox 24 74 > "$CURR_TTY" 2>&1
    wait "$pid" 2>/dev/null || true

    # Final summary as a scrollable box (in case the user scrolled past it).
    ui_show_result "$LOG" "Install result"
}

main "$@"
