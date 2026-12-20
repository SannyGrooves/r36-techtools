#!/bin/bash
# install.sh — install AIO Commander as an EmulationStation Port (development.md P5).
# Real scripts live on the ext4 root (/opt) so the exec bit and \n line endings
# survive; the Port entry on /roms is a thin wrapper (architecture.md §1).
set -e
SRC="$(cd "$(dirname "$0")" && pwd)"
DEST=/opt/aio-commander

sudo install -d "$DEST"
sudo install -m 755 "$SRC"/*.sh "$SRC"/*.py "$DEST"/
# don't clobber an existing, edited config
if [ ! -f "$DEST/aio-commander.conf" ]; then
    sudo install -m 644 "$SRC/aio-commander.conf" "$DEST/aio-commander.conf"
fi

# Port entry on /roms (thin wrapper; real scripts live on ext4 /opt).
PORT_ENTRY="/roms/ports/AIO Commander.sh"
sudo install -d /roms/ports
printf '#!/bin/bash\nexec /opt/aio-commander/launch.sh\n' \
    | sudo tee "$PORT_ENTRY" >/dev/null
sudo chmod +x "$PORT_ENTRY" 2>/dev/null || true   # exec bit may not stick on exFAT/FAT

echo "Installed to $DEST and $PORT_ENTRY."
echo "Restart EmulationStation, then open Ports > AIO Commander."
echo "First: run Wifi Toggle > \"Disable Wi-Fi & Detect Usb Media\" to free the OTG port."
