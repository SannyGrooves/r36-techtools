#!/bin/bash
# "AIO Commander.sh" — EmulationStation Ports entry for dArkOSRE-R36 (R36 Ultra).
#
# Drop this file and its ./aiocommander/ data folder into /roms/ports/ and the
# app appears in EmulationStation's Ports list. It is self-contained: it runs
# the bundled scripts straight from /roms/ports, so no separate install step is
# required. If the app has also been installed to the ext4 root (via
# aiocommander/install.sh), that copy is preferred — ext4 guarantees exec bits
# and LF line endings (architecture.md §1, development.md P5).
#
# How ES invokes a Port (dArkOS es_systems.cfg, confirmed in the reference repo
# southoz/dArkOSRE-R36):
#     sudo perfmax %GOVERNOR% %ROM%; nice -n -19 %ROM%; sudo perfnorm
# so CPU/GPU governors are already boosted and restored around us — nothing to
# do here for that. %ROM% is this script.
#
# For authorised testing and learning only — see r36-kali-tools.md §9.

PORTDIR="$(cd "$(dirname "$0")" && pwd)"
APP="$PORTDIR/aiocommander"

# Prefer an installed ext4 copy when present (newer/edited, guaranteed exec bits).
[ -f /opt/aio-commander/launch.sh ] && APP="/opt/aio-commander"

# Self-elevate to root, like the stock dArkOS Options scripts. Re-exec through
# bash so the bundled scripts never depend on the exec bit sticking on an
# exFAT/FAT /roms partition.
if [ "$(id -u)" -ne 0 ]; then
    exec sudo -- /bin/bash "$0" "$@"
fi

# Best-effort: make the bundle executable where the mount honours it (a no-op on
# FAT, which presents every file as executable anyway).
chmod +x "$APP"/*.sh "$APP"/*.py 2>/dev/null || true

if [ ! -f "$APP/launch.sh" ]; then
    echo "AIO Commander: launcher not found at $APP/launch.sh" > /dev/tty1
    sleep 3
    exit 1
fi

exec /bin/bash "$APP/launch.sh" "$@"
