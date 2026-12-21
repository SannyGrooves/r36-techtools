# AIO Commander — the app

The EmulationStation **Port** app for the R36 Ultra (dArkOSRE-R36). On launch it
detects an **AIO V1.4** board (ESP32-S2 / Marauder) on the USB-C **OTG** port and
opens a complete Wi-Fi tooling menu; with no board it hands off to the **NZEUS
Deck** standard apps (or an interim message until the Deck is ported).

These scripts implement the design docs in the project
(`development.md` phases P1–P6, `app-spec.md` the authoritative spec,
`architecture.md`, `feature-menu.md`).

> **For authorised testing and learning only.** The radio tools (Wi-Fi
> capture/deauth, etc.) are for your own equipment or explicitly authorised
> tests. **Design stage — nothing has been run on hardware.** Points that need a
> device check are tagged `VERIFY` in the source.

## Files

| File | Role | Phase |
|---|---|---|
| `launch.sh` | launcher: console setup, detect, branch, lifecycle (exit 42 restarts) | P2 |
| `aio-detect.sh` | 2-stage board detector (303a node → Marauder handshake) | P1 |
| `aio-probe.py` | the Marauder handshake probe (stage 2) | P1 |
| `aio-commander.sh` | the complete menu (Recon/Sniffers/Attacks/Captures/Device/…) | P3 |
| `aio-cmd.py` | Marauder serial client (send a CLI line, print the reply) | P3 |
| `aio-ui.sh` | shared helpers: console/gptokeyb setup, authorised-use gate, Deck hand-off | P3 |
| `captures.sh` | pull SPIFFS captures; offline crack (hcxtools → aircrack-ng) | P3/P6 |
| `settings.sh` | edit `aio-commander.conf` (port, baud, detect mode); About | P6 |
| `install-deps.sh` | **in-menu** "Install all packages/tools": apt+pip over the console Wi-Fi | P5 |
| `aio-commander.conf` | device config (port, VID:PID, Deck command, timeouts) | P0 |
| `install.sh` | install to `/opt/aio-commander` + the `/roms/ports` wrapper | P5 |

## Detection (app-spec.md §2)

1. **Stage 1** — a `/dev/ttyACM*`/`/dev/ttyUSB*` node whose USB vendor id is
   Espressif's `303a` (an ESP32-S3 probe shares the VID, so a bare node check
   isn't enough).
2. **Stage 2** — that port answers like Marauder (`aio-probe.py` sends a short,
   side-effect-free line and looks for a Marauder-shaped reply).

`aio-detect.sh` exits `0` = present & answering, `2` = device present but not
answering (launcher shows the 3-choice ambiguous dialog, §2.3), `1` = nothing.

## Install (on the device)

```bash
# 1. Free the OTG port (dArkOS): Wifi Toggle > "Disable Wi-Fi & Detect Usb Media"
# 2. Install the app + Port entry:
bash aio-commander/install.sh
# 3. Restart EmulationStation, open Ports > "AIO Commander"
```

### Package dependencies (the "dependencies not installed" errors)

Every radio tool drives the board through `aio-cmd.py`/`aio-probe.py`, which need
**pyserial** — on a fresh dArkOS build that's missing, so *every* tool reports
"pyserial is not installed". The capture/crack steps likewise need `hcxtools` and
`aircrack-ng`. Install the whole set in one go:

- **From the menu:** open **AIO Commander → "Install all packages / tools"**
  (`install-deps.sh`). It re-enables the console Wi-Fi (this drops the board —
  re-plug it afterwards), runs `apt`/`pip` for the full list, and shows a
  pass/fail summary.
- **By hand:**
  ```bash
  sudo apt install dialog python3-serial picocom usbutils \
                   hcxtools aircrack-ng hashcat tshark
  pip3 install --break-system-packages esptool
  ```

> Note: freeing the OTG port for the board turns the console Wi-Fi **off**, so the
> in-menu installer turns it back on to download — which reclaims the USB bus and
> disconnects the board until you re-plug it.

Edit `/opt/aio-commander/aio-commander.conf` for your board's port, VID:PID,
detection mode and the Deck launch command.

## Status / VERIFY

The exact Marauder CLI verbs (`scanap`, `sniffpmkid`, `attack -t …`, the status
and SPIFFS-export commands), the serial node (`ttyACM0` vs `ttyUSB0`), the board
PID, the probe signature, and the `DECK_CMD` path all need confirming on the
device against the installed firmware. They are marked `VERIFY` in the source and
tracked in the project's `reportphases.md`.
