# AIO Commander — marketing site

A single-page marketing website for **AIO Commander**, an EmulationStation Port
app for the R36 Ultra handheld (dArkOSRE-R36). It detects an **AIO V1.4** radio
board on the USB-C OTG port and opens a complete menu of Wi-Fi tools (ESP32
Marauder), or falls back to the **NZEUS Deck** standard apps when no board is
present.

## Files

- `index.html` — the whole site. Self-contained: one HTML document with inline
  CSS and SVG, Google Fonts (IBM Plex Mono / IBM Plex Sans) loaded from the CDN.
  No build step.

## View it

Open `index.html` in any browser, or serve the folder:

```bash
python3 -m http.server 8000
# then open http://localhost:8000
```

### GitHub Pages

The site is a static `index.html` at the repo root, so it can be served as-is:
**Settings → Pages → Branch: `main` / root**.

## Content

Everything on the page is drawn from the project's design docs — `development.md`,
`features.md`, `feature-menu.md`, `README.md` and the app spec: the two-mode
branch, the AIO radio tools, the Deck app catalogue, the three-radio function
switch, the capture→crack workflow, and the hardware notes. The GUI mockups (the
handheld, the dialog menu, the Deck home grid, the function switch) are rendered
in CSS/SVG.

> **For authorised testing and learning only.** The board's radio tools are for
> your own equipment or explicitly authorised tests. The project is at design
> stage; nothing has been run on hardware yet.
