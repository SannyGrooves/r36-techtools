AIO COMMANDER R36 Ultra  [Two modes](#modes) [Radio tools](#radio) [Deck apps](#deck) [The board](#board) [Hardware](#specs)  [GitHub ↗](https://github.com/SannyGrooves/r36-techtools)       EmulationStation Port · dArkOSRE-R36

# Plug in the board. Open the complete menu.

One Port app for the R36 Ultra handheld. It looks for the AIO V1.4 radio board on the USB-C OTG port and branches — a full Wi-Fi toolkit when it's there, the NZEUS Deck when it isn't.

  **The requirement, in one line.** Plug the AIO V1.4 board into the OTG port and launch → a complete menu opens with all the radio tools. Launch with **no board** → you get the NZEUS Deck standard apps.   [See how it branches →](#modes) [Read the docs](https://github.com/SannyGrooves/r36-techtools)   ESP32-S2 · Marauder 720×720 panel dialog + gptokeyb pad-only            AIO Commander — complete menu  Board on /dev/ttyACM0

- 1 AIO Radio Tools▸
- 2 NZEUS Deck apps▸
- 3 Captures & analysis▸
- 4 Board & serial▸
- 5 Settings / About▸
- 6 Exit to EmulationStation

  ▲▼ move · A select · B back● board                The branch

## One launch, two worlds

On every launch the app runs a fast, side-effect-free detector on the serial port, then opens the right mode. Exit returns cleanly to EmulationStation.

   launch "AIO Commander" → board on OTG port? YES → complete menu · NO → NZEUS Deck    ● Board present

### Complete menu

The dialog menu opens with everything: the board's radio tools plus every Deck app, driven entirely from the pad.

- **AIO Radio Tools** — Wi-Fi scan, sniff, capture, attack, wardrive over Marauder's serial CLI
- **Captures & analysis** — pull from the board, crack offline with hcxtools / aircrack-ng
- **NZEUS Deck apps** — the full standard-app set, one menu entry away
- **Board & serial** — raw console, re-detect, firmware notes

   ○ Board absent

### NZEUS Deck

No board detected, so the app launches straight into the Deck — the handheld's computer side.

- **Terminal, Files, Editor, Notes, Python** and a syntax-colouring code editor
- **Media & web** — music, video, picture viewer, NetSurf browser
- **Bench & car** — electronics calculators, Arduino monitor, OBD-II scanner
- **Desktop mode** — windows, taskbar, mouse support

         AIO Radio Tools · needs the board

## Wi-Fi tooling on the board's own radio

The ESP32-S2 runs ESP32 Marauder firmware and answers over native USB-CDC — no display or buttons needed on the board, which has none. Everything streams to the handheld. Authorised targets only.

### Scan APs & stations

List nearby access points and clients with channels and signal, 2.4 GHz only.

 ● needs board

### Sniffers

Beacon, probe, deauth and EAPOL sniffing, streamed live to the R36S.

 ● needs board

### Handshake / PMKID capture

Capture WPA material from **your own** AP into the board's SPIFFS, then pull it over serial.

 ● needs board

### Attacks (deauth / beacon)

Deauthentication and beacon spam. Gated behind an authorised-use prompt and your own targets.

 ● needs board

### Wardrive

Log APs while moving. No GPS on this board, so the log is location-less.

 ● needs board

### Sub-GHz & 2.4 GHz

CC1101 and nRF24 placeholders. Marauder doesn't drive these radios — they need custom firmware.

 ▲ custom firmware         NZEUS Deck · works with or without the board

## The standard apps

A full handheld computer on top of the games OS: a terminal, file manager, editor, bench tools and a car scanner, all driven with the buttons. Drawn at 640×480 and letterboxed on the Ultra's panel.

     NZEUS Deck⚠ console Wi-Fi off · 10:33 · 84%  Terminal Files Editor Notes Python Calc Clock Images Music Video Web Car Terminal here Dev tools Settings Health

#### Shell & UI

Home · Desktop mode · Task managerDev toolbox · Key vault · Screenshots

#### Everyday

Terminal · Files (+ PDF) · EditorNotes · Python · Calculator · Clock · Images

#### Media & web

Music (MP3/WAV) · Videos · NetSurf

#### Connectivity

Wi-Fi app · Bluetooth + scannerGame controllers · Claude · WhatsApp

#### Bench & car

Electronics · Arduino monitorProbe · OBD-II car scanner + PDF reports

#### Store

App Store — ships disabled by default         AIO V1.4 board

## Three radios, one switch

A Banggood AIO V1.4 built to the Flipper Zero Wi-Fi Dev Board footprint. A front switch selects the radio; only the Wi-Fi position runs on the ESP32 and reaches the R36S today. Don't hot-plug a module while the board is powered.

    Front function switch  2.4 GHz
nRF24 Wi-Fi
ESP32-S2 Sub-GHz
CC1101

- #### Wi-Fi — green LED ESP32-S2 running Marauder. Native USB-CDC, so it drives from the handheld with no extra hardware. 2.4 GHz only; no Bluetooth on this chip. reaches R36S
- #### 2.4 GHz — red LED nRF24 raw transceiver. On the reference design it answers a Flipper's SPI, not Marauder — needs custom firmware to reach from here. custom fw
- #### Sub-GHz — blue LED CC1101 at 300–928 MHz. Same story: wired for a Flipper's sub-GHz subsystem, not the ESP32. Custom firmware only. custom fw

        Capture → crack

## From handshake to result

Capture on the board, analyse on the handheld. The A35 CPU is slow for cracking, so copy to a PC or GPU for a real audit.

### Capture

Grab a WPA handshake or PMKID from your own AP into the board's SPIFFS.

### Pull

Copy the capture off the board over serial — the no-SD export path into `~/aio-captures`.

### Convert

Run `hcxtools` to turn the capture into a hash the crackers read.

### Crack

Inspect with `aircrack-ng` / `hashcat`, or `tshark` to read the packets.

        Hardware

## What it runs on

dArkOSRE-R36 on an R36 Ultra clone. The app behaves like the stock Options and Ports scripts: self-elevating to root, user ark, dialog + gptokeyb on /dev/tty1.

   RK3326SoC4× Cortex-A35, Mali-G31. Around 1 GB RAM. 720×720Panel (R36 Ultra)Deck draws 640×480, centred and letterboxed. OTGUSB-C host portFreed from the internal Wi-Fi via Wifi Toggle before the board enumerates. PortEmulationStation entryLives in /roms/ports; scripts on /opt.

### For authorised testing and learning only

The radio tools — Wi-Fi capture and deauth, and the Sub-GHz and 2.4 GHz paths — are for your own equipment or explicitly authorised tests only. The attack entries ask you to confirm authorised use and accept only your own targets. Status: design stage, nothing has been run on hardware yet; device-specific points are tagged VERIFY in the docs.

        AIO COMMANDER One app · board → tools · no board → Deck   ▲ Design stage — not yet tested on hardware [github.com/SannyGrooves/r36-techtools ↗](https://github.com/SannyGrooves/r36-techtools)
