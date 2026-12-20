# `roms/ports/` — the deployable Port

This is the **ready-to-copy** layout for running **AIO Commander** on a
dArkOSRE-R36 console (R36 Ultra). Copy the two items here into the console's
`/roms/ports/` folder and the app shows up in EmulationStation's **Ports** list.

```
roms/ports/
├─ AIO Commander.sh      ← the Port entry EmulationStation lists and runs
└─ aiocommander/         ← the app's scripts (data folder; ES ignores it — it
                            only lists *.sh / *.SH)
   ├─ launch.sh          detect the board, branch to a mode, loop on restart
   ├─ aio-detect.sh      2-stage detector (303a node → Marauder handshake)
   ├─ aio-probe.py       the handshake probe (stage 2)
   ├─ aio-commander.sh   the complete menu (board present)
   ├─ aio-cmd.py         Marauder serial client
   ├─ aio-ui.sh          shared console/gptokeyb/dialog helpers
   ├─ captures.sh        pull SPIFFS captures; offline crack
   ├─ settings.sh        edit the config; About
   └─ aio-commander.conf device config (port, VID:PID, Deck command, timeouts)
```

## Install on the console

1. **Free the OTG port** (dArkOS): run **Wifi Toggle → "Disable Wi-Fi & Detect
   Usb Media"** so the dwc2 OTG port is in host mode and the internal Wi-Fi is
   off the bus. Only then will the AIO board enumerate. (Re-enable later with
   Wifi Toggle → "Enable Wi-Fi".)
2. Add the serial tools once (the app degrades gracefully without them, but the
   radio/crack features need them):
   ```bash
   sudo apt install picocom python3-serial hcxtools aircrack-ng
   ```
3. Copy **`AIO Commander.sh`** and the **`aiocommander/`** folder into
   `/roms/ports/` on the console (over the network, or onto the SD card's
   `EASYROMS`/roms partition).
4. Restart EmulationStation (or the console) so it re-scans Ports.
5. Open **Ports → AIO Commander**. With the board plugged in you get the
   complete Wi-Fi menu; with no board it hands off to the NZEUS Deck (or shows
   the interim message until the Deck is ported).

Edit `aiocommander/aio-commander.conf` for your board's serial node, VID:PID,
detection mode and the Deck launch command. The values marked `VERIFY` in the
source still need confirming against your board and the installed Marauder
firmware (tracked in the project's `reportphases.md`).

## How it runs (self-contained, no `/opt` needed)

`AIO Commander.sh` resolves its own folder, self-elevates to root like the stock
dArkOS Options scripts, and runs `aiocommander/launch.sh` through `bash` — so it
works directly from `/roms/ports` even on an exFAT/FAT partition where the exec
bit may not stick. If you *also* ran `aio-commander/install.sh` (which copies the
scripts to the ext4 root at `/opt/aio-commander`), that installed copy is
preferred automatically.

## Source of truth

The canonical, hand-edited scripts live in the repo's top-level
[`aio-commander/`](../../aio-commander/) folder. The copies here are a deploy
bundle. After editing anything under `aio-commander/`, run
[`sync-from-source.sh`](sync-from-source.sh) to refresh this folder, then commit
both.

---
**For authorised testing and learning only.** The radio tools (Wi-Fi
capture/deauth, Sub-GHz, 2.4 GHz) are for your own equipment or explicitly
authorised tests. See the project's `r36-kali-tools.md` §9. **Design stage —
nothing has been run on hardware yet.**
