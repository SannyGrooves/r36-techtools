#!/bin/bash
# sync-from-source.sh — refresh the bundled app in ./aiocommander/ from the
# canonical source in ../../aio-commander/.
#
# The canonical, hand-edited source of the app lives in the repo's
# `aio-commander/` folder. `roms/ports/aiocommander/` is a deploy copy so the
# whole `roms/ports/` tree can be copied straight onto the console's /roms
# partition. Run this after changing anything under aio-commander/ to keep the
# two in step, then commit both.
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
SRC="$(cd "$HERE/../../aio-commander" && pwd)"
DEST="$HERE/aiocommander"

mkdir -p "$DEST"
# Copy the runtime files only (scripts + config); skip install.sh, READMEs and
# __pycache__ — the Port entry handles launching, not installing.
for f in \
    aio-cmd.py aio-commander.conf aio-commander.sh aio-detect.sh \
    aio-probe.py aio-ui.sh captures.sh launch.sh settings.sh
do
    cp "$SRC/$f" "$DEST/$f"
done
chmod +x "$DEST"/*.sh "$DEST"/*.py 2>/dev/null || true
echo "Synced $DEST from $SRC."
