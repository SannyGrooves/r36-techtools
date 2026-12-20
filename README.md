<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>AIO Commander</title>
<meta name="claude:search" content="Marketing site for AIO Commander, an EmulationStation Port app for the R36 Ultra handheld. It detects a plugged-in AIO V1.4 radio board on the USB-C OTG port and opens a complete pentesting-style menu of Wi-Fi tools driven by ESP32 Marauder, or falls back to the NZEUS Deck standard apps when no board is present. The page shows rendered mockups of the handheld, its dialog menu and the Deck home grid, plus feature tables and hardware specs.">
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=IBM+Plex+Mono:wght@400;500;600;700&family=IBM+Plex+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
<style>
/* AIO Commander — radio-tooling handheld. Dark console world, amber signal accent,
   RGB triad (red/green/blue) only on the function switch. Mono display + Plex Sans body.
   Layout: full-bleed dark sections, centered content column, device mockups built in CSS/SVG. */
:root{
  color-scheme: dark;
  --bg:#0c0f14;
  --bg-2:#11161f;
  --panel:#151c27;
  --panel-2:#1b2432;
  --line:#28323f;
  --line-soft:#1f2834;
  --ink:#e8edf4;
  --ink-dim:#aab4c2;
  --ink-mute:#6f7d8f;
  --amber:#f5a623;
  --amber-soft:#ffcf7a;
  --sig-wifi:#54d98c;   /* ESP32 Wi-Fi, green LED */
  --sig-nrf:#ff5c62;    /* 2.4 GHz nRF24, red LED */
  --sig-sub:#4aa8ff;    /* sub-GHz CC1101, blue LED */
  --warn:#ffce54;
  --font-display:'IBM Plex Mono',ui-monospace,SFMono-Regular,Menlo,monospace;
  --font-body:'IBM Plex Sans',system-ui,-apple-system,Segoe UI,Roboto,sans-serif;
  --maxw:1080px;
  --radius:14px;
}
*{box-sizing:border-box}
html,body{margin:0}
body{
  background:var(--bg);
  color:var(--ink);
  font-family:var(--font-body);
  line-height:1.6;
  -webkit-font-smoothing:antialiased;
  font-size:17px;
  overflow-x:hidden;
}
a{color:var(--amber);text-decoration:none}
a:hover{text-decoration:underline}
:focus-visible{outline:2px solid var(--amber);outline-offset:2px;border-radius:4px}
img{max-width:100%}
h1,h2,h3{text-wrap:balance;line-height:1.15;margin:0}
.wrap{max-width:var(--maxw);margin:0 auto;padding:0 24px}
.mono{font-family:var(--font-display)}
.eyebrow{
  font-family:var(--font-display);
  font-size:12.5px;letter-spacing:.22em;text-transform:uppercase;
  color:var(--amber);font-weight:600;
  display:inline-flex;align-items:center;gap:10px;
}
.eyebrow::before{content:"";width:22px;height:1px;background:var(--amber);display:inline-block}
.tnum{font-variant-numeric:tabular-nums}

/* ---------- top nav ---------- */
header.nav{
  position:sticky;top:0;z-index:40;
  background:rgba(12,15,20,.82);
  backdrop-filter:blur(10px);
  border-bottom:1px solid var(--line-soft);
}
.nav-in{display:flex;align-items:center;justify-content:space-between;height:60px;gap:18px}
.brand{display:flex;align-items:center;gap:11px;font-family:var(--font-display);font-weight:700;letter-spacing:.04em}
.brand .dot{width:11px;height:11px;border-radius:50%;background:var(--sig-wifi);box-shadow:0 0 10px var(--sig-wifi)}
.brand small{color:var(--ink-mute);font-weight:500;font-size:12px;letter-spacing:.12em;text-transform:uppercase}
.nav-links{display:flex;gap:26px;font-size:14px;font-family:var(--font-display)}
.nav-links a{color:var(--ink-dim)}
.nav-links a:hover{color:var(--ink);text-decoration:none}
.nav-ghub{color:var(--ink-dim);font-size:13.5px;font-family:var(--font-display);border:1px solid var(--line);padding:7px 13px;border-radius:8px}
.nav-ghub:hover{border-color:var(--amber);color:var(--amber);text-decoration:none}
@media(max-width:760px){.nav-links{display:none}}

/* ---------- hero ---------- */
.hero{position:relative;padding:76px 0 60px;border-bottom:1px solid var(--line-soft);background:
  radial-gradient(1200px 520px at 78% -8%,rgba(245,166,35,.08),transparent 60%),
  radial-gradient(900px 600px at 8% 10%,rgba(74,168,255,.06),transparent 55%);
  overflow:hidden;
}
.hero-grid{display:grid;grid-template-columns:1.05fr .95fr;gap:52px;align-items:center}
.hero h1{font-family:var(--font-display);font-weight:700;font-size:clamp(34px,5vw,56px);letter-spacing:-.01em;margin:18px 0 0}
.hero h1 .glow{color:var(--amber)}
.lede{color:var(--ink-dim);font-size:19px;margin:20px 0 0;max-width:34ch}
.req{
  margin-top:26px;border:1px solid var(--line);border-left:3px solid var(--amber);
  background:linear-gradient(180deg,var(--panel),var(--bg-2));
  border-radius:10px;padding:16px 18px;font-size:15px;color:var(--ink-dim);
}
.req b{color:var(--ink)}
.hero-cta{margin-top:28px;display:flex;gap:14px;flex-wrap:wrap;align-items:center}
.btn{display:inline-flex;align-items:center;gap:9px;font-family:var(--font-display);font-weight:600;
  font-size:14.5px;padding:12px 20px;border-radius:9px;border:1px solid transparent;cursor:pointer}
.btn-primary{background:var(--amber);color:#1a1205}
.btn-primary:hover{background:var(--amber-soft);text-decoration:none}
.btn-ghost{border-color:var(--line);color:var(--ink-dim)}
.btn-ghost:hover{border-color:var(--ink-mute);color:var(--ink);text-decoration:none}
.chips{display:flex;gap:10px;flex-wrap:wrap;margin-top:22px}
.chip{font-family:var(--font-display);font-size:12px;letter-spacing:.04em;color:var(--ink-dim);
  border:1px solid var(--line);background:var(--panel);border-radius:999px;padding:6px 13px}
.chip .d{display:inline-block;width:7px;height:7px;border-radius:50%;margin-right:7px;vertical-align:middle}
@media(max-width:860px){.hero-grid{grid-template-columns:1fr;gap:40px}.hero{padding:52px 0 44px}.lede{max-width:none}}

/* ---------- device mockup ---------- */
.device{
  --screen:#07140d;
  width:100%;max-width:420px;margin:0 auto;aspect-ratio:1.42/1;
  background:linear-gradient(160deg,#20262f,#121720);
  border-radius:30px;border:1px solid #2c3542;
  box-shadow:0 30px 60px -20px rgba(0,0,0,.7),inset 0 1px 0 rgba(255,255,255,.05);
  padding:22px 20px;display:grid;grid-template-columns:62px 1fr 62px;align-items:center;gap:14px;
}
.device .controls{display:flex;flex-direction:column;align-items:center;gap:16px}
.dpad{width:46px;height:46px;position:relative}
.dpad::before,.dpad::after{content:"";position:absolute;background:#2b333f;border-radius:4px;box-shadow:inset 0 1px 0 rgba(255,255,255,.06)}
.dpad::before{left:16px;top:2px;width:14px;height:42px}
.dpad::after{top:16px;left:2px;width:42px;height:14px}
.stick{width:30px;height:30px;border-radius:50%;background:radial-gradient(circle at 35% 30%,#3a434f,#1c222b);border:1px solid #38414d}
.abxy{display:grid;grid-template-columns:repeat(2,20px);grid-template-rows:repeat(2,20px);gap:9px;transform:rotate(45deg)}
.abxy i{width:20px;height:20px;border-radius:50%;background:#2b333f;border:1px solid #39424e}
.abxy i.a{background:rgba(84,217,140,.25);border-color:var(--sig-wifi)}
.abxy i.b{background:rgba(255,92,98,.22);border-color:var(--sig-nrf)}
.screen{
  background:var(--screen);border-radius:10px;border:1px solid #0d2a1b;
  box-shadow:inset 0 0 0 3px #05100a,inset 0 0 40px rgba(0,0,0,.6);
  aspect-ratio:1/1;max-width:100%;overflow:hidden;position:relative;
  font-family:var(--font-display);
}
.scanlines{position:absolute;inset:0;pointer-events:none;background:repeating-linear-gradient(to bottom,rgba(0,0,0,0) 0 2px,rgba(0,0,0,.14) 2px 3px);mix-blend-mode:multiply;opacity:.6}
/* TUI dialog menu inside the screen */
.tui{position:absolute;inset:0;padding:10px;color:#8ff0b6;font-size:10px;line-height:1.42;display:flex;flex-direction:column}
.tui .bar{color:#0c1a12;background:#54d98c;padding:1px 6px;font-weight:700;letter-spacing:.03em}
.tui .box{flex:1;margin-top:6px;border:1px solid #2f7d53;border-radius:3px;padding:6px 9px;position:relative;min-height:0}
.tui .ttl{position:absolute;top:-8px;left:9px;background:var(--screen);padding:0 6px;color:#bdf7d3;font-weight:600}
.tui ul{list-style:none;margin:5px 0 0;padding:0}
.tui li{padding:1.5px 6px;border-radius:2px;display:flex;justify-content:space-between;gap:8px}
.tui li.sel{background:#54d98c;color:#06130c;font-weight:700}
.tui li .k{color:#5fae82}
.tui li.sel .k{color:#0b2015}
.tui .foot{margin-top:6px;color:#4f8d69;font-size:9px;display:flex;justify-content:space-between}
.tui .cur{color:#eafff2}
@media(max-width:520px){.device{grid-template-columns:50px 1fr 50px;padding:16px 12px}.device .controls{gap:11px}}

/* ---------- section scaffold ---------- */
section{padding:72px 0;border-bottom:1px solid var(--line-soft)}
.sec-head{max-width:640px;margin-bottom:40px}
.sec-head h2{font-family:var(--font-display);font-weight:700;font-size:clamp(26px,3.4vw,36px);margin-top:14px;letter-spacing:-.01em}
.sec-head p{color:var(--ink-dim);margin:14px 0 0;font-size:17px}

/* ---------- two modes ---------- */
.modes{display:grid;grid-template-columns:1fr 1fr;gap:26px}
.mode{border:1px solid var(--line);border-radius:var(--radius);background:linear-gradient(180deg,var(--panel),var(--bg-2));padding:26px;position:relative;overflow:hidden}
.mode::before{content:"";position:absolute;inset:0 0 auto 0;height:3px}
.mode.present::before{background:var(--sig-wifi)}
.mode.absent::before{background:var(--sig-sub)}
.mode .tag{font-family:var(--font-display);font-size:12px;letter-spacing:.14em;text-transform:uppercase;font-weight:600}
.mode.present .tag{color:var(--sig-wifi)}
.mode.absent .tag{color:var(--sig-sub)}
.mode h3{font-family:var(--font-display);font-size:21px;margin:10px 0 8px}
.mode p{color:var(--ink-dim);font-size:15px;margin:0 0 16px}
.mode ul{margin:0;padding-left:18px;color:var(--ink-dim);font-size:14.5px}
.mode ul li{margin:5px 0}
.mode ul li b{color:var(--ink)}
@media(max-width:800px){.modes{grid-template-columns:1fr}}

/* branch strip */
.branch{display:flex;align-items:center;justify-content:center;gap:0;margin:0 auto 40px;flex-wrap:wrap;font-family:var(--font-display);font-size:13.5px}
.branch .node{border:1px solid var(--line);background:var(--panel);border-radius:8px;padding:9px 15px;color:var(--ink-dim)}
.branch .node.start{color:var(--amber);border-color:rgba(245,166,35,.4)}
.branch .arm{color:var(--ink-mute);padding:0 14px;white-space:nowrap}
.branch .yes{color:var(--sig-wifi)}
.branch .no{color:var(--sig-sub)}

/* ---------- feature cards ---------- */
.cards{display:grid;grid-template-columns:repeat(3,1fr);gap:18px}
.card{border:1px solid var(--line);border-radius:var(--radius);background:var(--panel);padding:20px;position:relative}
.card .ic{width:34px;height:34px;margin-bottom:13px;color:var(--amber)}
.card h3{font-size:16.5px;font-family:var(--font-display);margin-bottom:7px}
.card p{color:var(--ink-dim);font-size:14px;margin:0}
.pill{display:inline-block;font-family:var(--font-display);font-size:10.5px;letter-spacing:.05em;padding:3px 8px;border-radius:5px;margin-top:13px;border:1px solid var(--line);color:var(--ink-mute)}
.pill.aio{color:var(--sig-wifi);border-color:rgba(84,217,140,.35);background:rgba(84,217,140,.07)}
.pill.fw{color:var(--warn);border-color:rgba(255,206,84,.35);background:rgba(255,206,84,.07)}
@media(max-width:860px){.cards{grid-template-columns:1fr 1fr}}
@media(max-width:560px){.cards{grid-template-columns:1fr}}

/* ---------- deck grid mockup ---------- */
.deck-split{display:grid;grid-template-columns:1fr 1fr;gap:44px;align-items:center}
.deck-screen{
  background:linear-gradient(160deg,#0f1b2b,#0a1119);border:1px solid #1d3147;border-radius:18px;
  box-shadow:0 24px 50px -22px rgba(0,0,0,.7),inset 0 0 0 3px #0a121c;
  padding:18px;aspect-ratio:1/1;max-width:440px;margin:0 auto;width:100%;
  display:flex;flex-direction:column;font-family:var(--font-display);
}
.deck-top{display:flex;justify-content:space-between;align-items:center;color:#a9c3e0;font-size:12px;margin-bottom:14px}
.deck-top .wifi{color:var(--ink-mute)}
.deck-grid{flex:1;display:grid;grid-template-columns:repeat(4,1fr);grid-auto-rows:1fr;gap:12px}
.tile{background:rgba(255,255,255,.035);border:1px solid rgba(255,255,255,.06);border-radius:11px;
  display:flex;flex-direction:column;align-items:center;justify-content:center;gap:7px;padding:6px 2px;color:#c3d2e4;font-size:9.5px;text-align:center}
.tile svg{width:26px;height:26px}
.tile.hl{background:rgba(245,166,35,.12);border-color:rgba(245,166,35,.5);color:var(--amber-soft)}
.deck-dots{display:flex;gap:6px;justify-content:center;margin-top:14px}
.deck-dots i{width:6px;height:6px;border-radius:50%;background:var(--ink-mute);opacity:.45}
.deck-dots i.on{background:var(--amber);opacity:1}
.applist{columns:2;column-gap:28px;font-size:14.5px;color:var(--ink-dim)}
.applist .grp{break-inside:avoid;margin-bottom:16px}
.applist .grp h4{font-family:var(--font-display);color:var(--ink);font-size:13px;letter-spacing:.08em;text-transform:uppercase;margin:0 0 6px}
.applist .grp span{display:block;padding:2px 0}
@media(max-width:860px){.deck-split{grid-template-columns:1fr;gap:34px}.applist{columns:1}}

/* ---------- function switch ---------- */
.switch-split{display:grid;grid-template-columns:.9fr 1.1fr;gap:44px;align-items:center}
.sw-board{background:linear-gradient(160deg,#10281b,#0a1710);border:1px solid #1d3a28;border-radius:16px;padding:28px;position:relative;box-shadow:inset 0 0 40px rgba(0,0,0,.4)}
.sw-board .label{font-family:var(--font-display);color:#6fbf90;font-size:12px;letter-spacing:.14em;text-transform:uppercase;text-align:center;margin-bottom:20px}
.sw-track{display:flex;justify-content:space-between;align-items:center;background:#0a140d;border:1px solid #1d3a28;border-radius:999px;padding:10px 14px;position:relative}
.sw-pos{display:flex;flex-direction:column;align-items:center;gap:8px;flex:1;z-index:2}
.sw-led{width:16px;height:16px;border-radius:50%;border:2px solid #0a140d}
.sw-pos .nm{font-family:var(--font-display);font-size:10.5px;color:var(--ink-mute);text-align:center}
.sw-pos.on .nm{color:var(--ink)}
.led-nrf{background:#3a1416}.sw-pos.on .led-nrf{background:var(--sig-nrf);box-shadow:0 0 14px var(--sig-nrf)}
.led-wifi{background:#143a24}.sw-pos.on .led-wifi{background:var(--sig-wifi);box-shadow:0 0 14px var(--sig-wifi)}
.led-sub{background:#122a42}.sw-pos.on .led-sub{background:var(--sig-sub);box-shadow:0 0 14px var(--sig-sub)}
.sw-rows{list-style:none;margin:0;padding:0}
.sw-rows li{display:grid;grid-template-columns:18px 1fr auto;gap:14px;align-items:baseline;padding:15px 0;border-bottom:1px solid var(--line-soft)}
.sw-rows li:last-child{border-bottom:0}
.sw-rows .k{width:12px;height:12px;border-radius:50%;align-self:center}
.sw-rows h4{font-family:var(--font-display);font-size:15.5px;margin:0}
.sw-rows p{margin:3px 0 0;color:var(--ink-dim);font-size:14px}
.rate{font-family:var(--font-display);font-size:11px;letter-spacing:.04em;padding:4px 9px;border-radius:6px;white-space:nowrap;align-self:center}
.rate.yes{color:var(--sig-wifi);background:rgba(84,217,140,.1);border:1px solid rgba(84,217,140,.3)}
.rate.fw{color:var(--warn);background:rgba(255,206,84,.1);border:1px solid rgba(255,206,84,.3)}
@media(max-width:800px){.switch-split{grid-template-columns:1fr;gap:32px}}

/* ---------- workflow ---------- */
.flow{display:grid;grid-template-columns:repeat(4,1fr);gap:16px;counter-reset:step}
.step{border:1px solid var(--line);border-radius:var(--radius);background:var(--panel);padding:20px 18px;position:relative}
.step::before{counter-increment:step;content:"0" counter(step);font-family:var(--font-display);font-weight:700;color:var(--amber);font-size:13px;letter-spacing:.1em}
.step h3{font-family:var(--font-display);font-size:15.5px;margin:9px 0 6px}
.step p{color:var(--ink-dim);font-size:13.5px;margin:0}
.step code{font-family:var(--font-display);color:var(--amber-soft);font-size:12.5px;background:rgba(245,166,35,.08);padding:1px 5px;border-radius:4px}
@media(max-width:860px){.flow{grid-template-columns:1fr 1fr}}
@media(max-width:480px){.flow{grid-template-columns:1fr}}

/* ---------- specs ---------- */
.spec-grid{display:grid;grid-template-columns:repeat(4,1fr);gap:18px}
.spec{border:1px solid var(--line);border-radius:12px;background:var(--panel);padding:20px}
.spec .v{font-family:var(--font-display);font-size:24px;font-weight:700;color:var(--ink)}
.spec .l{color:var(--ink-mute);font-size:13px;margin-top:5px}
.spec .s{color:var(--ink-dim);font-size:13px;margin-top:9px;line-height:1.45}
@media(max-width:860px){.spec-grid{grid-template-columns:1fr 1fr}}

/* ---------- legal banner ---------- */
.legal{background:linear-gradient(180deg,rgba(255,92,98,.06),transparent);border:1px solid rgba(255,92,98,.25);border-radius:var(--radius);padding:26px 28px;display:flex;gap:20px;align-items:flex-start}
.legal svg{width:30px;height:30px;color:var(--sig-nrf);flex-shrink:0;margin-top:2px}
.legal h3{font-family:var(--font-display);font-size:17px;margin:0 0 7px}
.legal p{color:var(--ink-dim);font-size:14.5px;margin:0}

/* ---------- footer ---------- */
footer{padding:46px 0 60px;color:var(--ink-mute);font-size:13.5px}
.foot-in{display:flex;justify-content:space-between;gap:24px;flex-wrap:wrap;align-items:center}
.foot-in .mono{color:var(--ink-dim)}
.status-note{font-family:var(--font-display);font-size:12px;color:var(--warn);border:1px solid rgba(255,206,84,.3);background:rgba(255,206,84,.06);border-radius:8px;padding:9px 14px;display:inline-flex;gap:8px;align-items:center}

@media(prefers-reduced-motion:no-preference){
  .pulse{animation:pulse 2.4s ease-in-out infinite}
  @keyframes pulse{0%,100%{opacity:1}50%{opacity:.4}}
}
</style>
</head>
<body>

<header class="nav">
  <div class="wrap nav-in">
    <div class="brand"><span class="dot pulse"></span>AIO&nbsp;COMMANDER <small>R36&nbsp;Ultra</small></div>
    <nav class="nav-links">
      <a href="#modes">Two modes</a>
      <a href="#radio">Radio tools</a>
      <a href="#deck">Deck apps</a>
      <a href="#board">The board</a>
      <a href="#specs">Hardware</a>
    </nav>
    <a class="nav-ghub" href="https://github.com/SannyGrooves/r36-techtools">GitHub ↗</a>
  </div>
</header>

<!-- ============ HERO ============ -->
<section class="hero" style="border-bottom:1px solid var(--line-soft)">
  <div class="wrap hero-grid">
    <div>
      <span class="eyebrow">EmulationStation Port · dArkOSRE-R36</span>
      <h1>Plug in the board.<br>Open the <span class="glow">complete menu</span>.</h1>
      <p class="lede">One Port app for the R36 Ultra handheld. It looks for the AIO V1.4 radio board on the USB-C OTG port and branches — a full Wi-Fi toolkit when it's there, the NZEUS Deck when it isn't.</p>
      <div class="req">
        <b>The requirement, in one line.</b> Plug the AIO V1.4 board into the OTG port and launch → a complete menu opens with all the radio tools. Launch with <b>no board</b> → you get the NZEUS Deck standard apps.
      </div>
      <div class="hero-cta">
        <a class="btn btn-primary" href="#modes">See how it branches →</a>
        <a class="btn btn-ghost" href="https://github.com/SannyGrooves/r36-techtools">Read the docs</a>
      </div>
      <div class="chips">
        <span class="chip"><span class="d" style="background:var(--sig-wifi)"></span>ESP32-S2 · Marauder</span>
        <span class="chip"><span class="d" style="background:var(--sig-sub)"></span>720×720 panel</span>
        <span class="chip"><span class="d" style="background:var(--amber)"></span>dialog + gptokeyb</span>
        <span class="chip"><span class="d" style="background:var(--ink-mute)"></span>pad-only</span>
      </div>
    </div>

    <!-- device mockup: AIO Commander dialog menu -->
    <div>
      <div class="device" role="img" aria-label="R36 Ultra handheld showing the AIO Commander dialog menu with the board detected">
        <div class="controls">
          <div class="dpad"></div>
          <div class="stick"></div>
        </div>
        <div class="screen">
          <div class="tui">
            <div class="bar">AIO Commander — complete menu</div>
            <div class="box">
              <span class="ttl">Board on /dev/ttyACM0</span>
              <ul>
                <li class="sel"><span><span class="k">1</span>&nbsp; AIO Radio Tools</span><span>▸</span></li>
                <li><span><span class="k">2</span>&nbsp; NZEUS Deck apps</span><span>▸</span></li>
                <li><span><span class="k">3</span>&nbsp; Captures &amp; analysis</span><span>▸</span></li>
                <li><span><span class="k">4</span>&nbsp; Board &amp; serial</span><span>▸</span></li>
                <li><span><span class="k">5</span>&nbsp; Settings / About</span><span>▸</span></li>
                <li><span><span class="k">6</span>&nbsp; Exit to EmulationStation</span><span></span></li>
              </ul>
            </div>
            <div class="foot"><span class="cur">▲▼ move · A select · B back</span><span>● board</span></div>
          </div>
          <div class="scanlines"></div>
        </div>
        <div class="controls">
          <div class="abxy"><i class="x"></i><i class="a"></i><i class="b"></i><i class="y"></i></div>
          <div class="stick"></div>
        </div>
      </div>
    </div>
  </div>
</section>

<!-- ============ TWO MODES ============ -->
<section id="modes">
  <div class="wrap">
    <div class="sec-head">
      <span class="eyebrow">The branch</span>
      <h2>One launch, two worlds</h2>
      <p>On every launch the app runs a fast, side-effect-free detector on the serial port, then opens the right mode. Exit returns cleanly to EmulationStation.</p>
    </div>

    <div class="branch">
      <span class="node start">launch "AIO Commander"</span>
      <span class="arm">→ board on OTG port?</span>
      <span class="node"><span class="yes">YES</span> → complete menu</span>
      <span class="arm">·</span>
      <span class="node"><span class="no">NO</span> → NZEUS Deck</span>
    </div>

    <div class="modes">
      <div class="mode present">
        <span class="tag">● Board present</span>
        <h3>Complete menu</h3>
        <p>The dialog menu opens with everything: the board's radio tools plus every Deck app, driven entirely from the pad.</p>
        <ul>
          <li><b>AIO Radio Tools</b> — Wi-Fi scan, sniff, capture, attack, wardrive over Marauder's serial CLI</li>
          <li><b>Captures &amp; analysis</b> — pull from the board, crack offline with hcxtools / aircrack-ng</li>
          <li><b>NZEUS Deck apps</b> — the full standard-app set, one menu entry away</li>
          <li><b>Board &amp; serial</b> — raw console, re-detect, firmware notes</li>
        </ul>
      </div>
      <div class="mode absent">
        <span class="tag">○ Board absent</span>
        <h3>NZEUS Deck</h3>
        <p>No board detected, so the app launches straight into the Deck — the handheld's computer side.</p>
        <ul>
          <li><b>Terminal, Files, Editor, Notes, Python</b> and a syntax-colouring code editor</li>
          <li><b>Media &amp; web</b> — music, video, picture viewer, NetSurf browser</li>
          <li><b>Bench &amp; car</b> — electronics calculators, Arduino monitor, OBD-II scanner</li>
          <li><b>Desktop mode</b> — windows, taskbar, mouse support</li>
        </ul>
      </div>
    </div>
  </div>
</section>

<!-- ============ RADIO TOOLS ============ -->
<section id="radio">
  <div class="wrap">
    <div class="sec-head">
      <span class="eyebrow" style="color:var(--sig-wifi)">AIO Radio Tools · needs the board</span>
      <h2>Wi-Fi tooling on the board's own radio</h2>
      <p>The ESP32-S2 runs ESP32 Marauder firmware and answers over native USB-CDC — no display or buttons needed on the board, which has none. Everything streams to the handheld. Authorised targets only.</p>
    </div>

    <div class="cards">
      <div class="card">
        <svg class="ic" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><path d="M5 12.5a10 10 0 0 1 14 0M8 15.5a6 6 0 0 1 8 0"/><circle cx="12" cy="19" r="1.2" fill="currentColor" stroke="none"/></svg>
        <h3>Scan APs &amp; stations</h3>
        <p>List nearby access points and clients with channels and signal, 2.4 GHz only.</p>
        <span class="pill aio">● needs board</span>
      </div>
      <div class="card">
        <svg class="ic" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><path d="M3 12h3l2-6 4 14 3-9 2 4h4"/></svg>
        <h3>Sniffers</h3>
        <p>Beacon, probe, deauth and EAPOL sniffing, streamed live to the R36S.</p>
        <span class="pill aio">● needs board</span>
      </div>
      <div class="card">
        <svg class="ic" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><rect x="4" y="10" width="16" height="10" rx="2"/><path d="M8 10V7a4 4 0 0 1 8 0v3"/></svg>
        <h3>Handshake / PMKID capture</h3>
        <p>Capture WPA material from <b>your own</b> AP into the board's SPIFFS, then pull it over serial.</p>
        <span class="pill aio">● needs board</span>
      </div>
      <div class="card">
        <svg class="ic" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><path d="M13 2 4 14h7l-1 8 9-12h-7z"/></svg>
        <h3>Attacks (deauth / beacon)</h3>
        <p>Deauthentication and beacon spam. Gated behind an authorised-use prompt and your own targets.</p>
        <span class="pill aio">● needs board</span>
      </div>
      <div class="card">
        <svg class="ic" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><circle cx="12" cy="10" r="3"/><path d="M12 2a8 8 0 0 0-8 8c0 5 8 12 8 12s8-7 8-12a8 8 0 0 0-8-8z"/></svg>
        <h3>Wardrive</h3>
        <p>Log APs while moving. No GPS on this board, so the log is location-less.</p>
        <span class="pill aio">● needs board</span>
      </div>
      <div class="card">
        <svg class="ic" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg>
        <h3>Sub-GHz &amp; 2.4 GHz</h3>
        <p>CC1101 and nRF24 placeholders. Marauder doesn't drive these radios — they need custom firmware.</p>
        <span class="pill fw">▲ custom firmware</span>
      </div>
    </div>
  </div>
</section>

<!-- ============ DECK APPS ============ -->
<section id="deck">
  <div class="wrap">
    <div class="sec-head">
      <span class="eyebrow" style="color:var(--sig-sub)">NZEUS Deck · works with or without the board</span>
      <h2>The standard apps</h2>
      <p>A full handheld computer on top of the games OS: a terminal, file manager, editor, bench tools and a car scanner, all driven with the buttons. Drawn at 640×480 and letterboxed on the Ultra's panel.</p>
    </div>

    <div class="deck-split">
      <!-- deck home grid mockup -->
      <div class="deck-screen" role="img" aria-label="NZEUS Deck home screen, a grid of app tiles">
        <div class="deck-top"><span>NZEUS Deck</span><span class="wifi">⚠ console Wi-Fi off · 10:33 · 84%</span></div>
        <div class="deck-grid">
          <div class="tile"><svg viewBox="0 0 24 24" fill="none" stroke="#54d98c" stroke-width="1.5"><rect x="3" y="4" width="18" height="16" rx="2"/><path d="M7 9l3 3-3 3M13 15h4"/></svg>Terminal</div>
          <div class="tile"><svg viewBox="0 0 24 24" fill="none" stroke="#f5a623" stroke-width="1.5"><path d="M3 7h6l2 2h10v9a2 2 0 0 1-2 2H3z"/></svg>Files</div>
          <div class="tile"><svg viewBox="0 0 24 24" fill="none" stroke="#4aa8ff" stroke-width="1.5"><path d="M4 4h16v16H4z"/><path d="M8 9h8M8 13h5"/></svg>Editor</div>
          <div class="tile"><svg viewBox="0 0 24 24" fill="none" stroke="#c9b3ff" stroke-width="1.5"><path d="M6 3h9l5 5v13H6z"/><path d="M14 3v5h5"/></svg>Notes</div>
          <div class="tile"><svg viewBox="0 0 24 24" fill="none" stroke="#54d98c" stroke-width="1.5"><path d="M12 3c4 2 4 8 0 8s-4 6 0 8"/><path d="M7 7h.01M17 15h.01"/></svg>Python</div>
          <div class="tile"><svg viewBox="0 0 24 24" fill="none" stroke="#ffce54" stroke-width="1.5"><rect x="5" y="3" width="14" height="18" rx="2"/><path d="M8 7h8M8 11h2M12 11h2M8 15h2M12 15h2"/></svg>Calc</div>
          <div class="tile"><svg viewBox="0 0 24 24" fill="none" stroke="#ff8fb0" stroke-width="1.5"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg>Clock</div>
          <div class="tile"><svg viewBox="0 0 24 24" fill="none" stroke="#4aa8ff" stroke-width="1.5"><rect x="3" y="5" width="18" height="14" rx="2"/><circle cx="9" cy="11" r="2"/><path d="M3 17l5-3 4 2 3-2 6 4"/></svg>Images</div>
          <div class="tile"><svg viewBox="0 0 24 24" fill="none" stroke="#54d98c" stroke-width="1.5"><path d="M9 18V6l10-2v12"/><circle cx="6" cy="18" r="2.5"/><circle cx="16" cy="16" r="2.5"/></svg>Music</div>
          <div class="tile"><svg viewBox="0 0 24 24" fill="none" stroke="#ff5c62" stroke-width="1.5"><rect x="3" y="6" width="18" height="12" rx="2"/><path d="M10 9l5 3-5 3z"/></svg>Video</div>
          <div class="tile"><svg viewBox="0 0 24 24" fill="none" stroke="#4aa8ff" stroke-width="1.5"><circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3c3 3 3 15 0 18M12 3c-3 3-3 15 0 18"/></svg>Web</div>
          <div class="tile"><svg viewBox="0 0 24 24" fill="none" stroke="#ffce54" stroke-width="1.5"><path d="M4 13a8 8 0 0 1 16 0"/><path d="M4 13v3h16v-3M10 13l4-4"/></svg>Car</div>
          <div class="tile hl"><svg viewBox="0 0 24 24" fill="none" stroke="#ffcf7a" stroke-width="1.5"><path d="M4 7h16M4 12h16M4 17h10"/></svg>Terminal here</div>
          <div class="tile"><svg viewBox="0 0 24 24" fill="none" stroke="#54d98c" stroke-width="1.5"><path d="M7 8l-4 4 4 4M17 8l4 4-4 4M13 6l-2 12"/></svg>Dev tools</div>
          <div class="tile"><svg viewBox="0 0 24 24" fill="none" stroke="#c3d2e4" stroke-width="1.5"><circle cx="12" cy="8" r="3"/><path d="M5 20a7 7 0 0 1 14 0"/></svg>Settings</div>
          <div class="tile"><svg viewBox="0 0 24 24" fill="none" stroke="#ff8fb0" stroke-width="1.5"><path d="M9 3h6l1 4-2 1a6 6 0 0 1 0 0l2 1-1 4H9l-1-4 2-1-2-1z"/></svg>Health</div>
        </div>
        <div class="deck-dots"><i class="on"></i><i></i><i></i></div>
      </div>

      <!-- app catalogue -->
      <div class="applist">
        <div class="grp"><h4>Shell &amp; UI</h4><span>Home · Desktop mode · Task manager</span><span>Dev toolbox · Key vault · Screenshots</span></div>
        <div class="grp"><h4>Everyday</h4><span>Terminal · Files (+ PDF) · Editor</span><span>Notes · Python · Calculator · Clock · Images</span></div>
        <div class="grp"><h4>Media &amp; web</h4><span>Music (MP3/WAV) · Videos · NetSurf</span></div>
        <div class="grp"><h4>Connectivity</h4><span>Wi-Fi app · Bluetooth + scanner</span><span>Game controllers · Claude · WhatsApp</span></div>
        <div class="grp"><h4>Bench &amp; car</h4><span>Electronics · Arduino monitor</span><span>Probe · OBD-II car scanner + PDF reports</span></div>
        <div class="grp"><h4>Store</h4><span>App Store — ships disabled by default</span></div>
      </div>
    </div>
  </div>
</section>

<!-- ============ THE BOARD / FUNCTION SWITCH ============ -->
<section id="board">
  <div class="wrap">
    <div class="sec-head">
      <span class="eyebrow">AIO V1.4 board</span>
      <h2>Three radios, one switch</h2>
      <p>A Banggood AIO V1.4 built to the Flipper Zero Wi-Fi Dev Board footprint. A front switch selects the radio; only the Wi-Fi position runs on the ESP32 and reaches the R36S today. Don't hot-plug a module while the board is powered.</p>
    </div>

    <div class="switch-split">
      <div class="sw-board">
        <div class="label">Front function switch</div>
        <div class="sw-track">
          <div class="sw-pos"><span class="sw-led led-nrf"></span><span class="nm">2.4 GHz<br>nRF24</span></div>
          <div class="sw-pos on"><span class="sw-led led-wifi"></span><span class="nm">Wi-Fi<br>ESP32-S2</span></div>
          <div class="sw-pos"><span class="sw-led led-sub"></span><span class="nm">Sub-GHz<br>CC1101</span></div>
        </div>
      </div>

      <ul class="sw-rows">
        <li>
          <span class="k" style="background:var(--sig-wifi)"></span>
          <div><h4>Wi-Fi — green LED</h4><p>ESP32-S2 running Marauder. Native USB-CDC, so it drives from the handheld with no extra hardware. 2.4 GHz only; no Bluetooth on this chip.</p></div>
          <span class="rate yes">reaches R36S</span>
        </li>
        <li>
          <span class="k" style="background:var(--sig-nrf)"></span>
          <div><h4>2.4 GHz — red LED</h4><p>nRF24 raw transceiver. On the reference design it answers a Flipper's SPI, not Marauder — needs custom firmware to reach from here.</p></div>
          <span class="rate fw">custom fw</span>
        </li>
        <li>
          <span class="k" style="background:var(--sig-sub)"></span>
          <div><h4>Sub-GHz — blue LED</h4><p>CC1101 at 300–928 MHz. Same story: wired for a Flipper's sub-GHz subsystem, not the ESP32. Custom firmware only.</p></div>
          <span class="rate fw">custom fw</span>
        </li>
      </ul>
    </div>
  </div>
</section>

<!-- ============ CAPTURE WORKFLOW ============ -->
<section>
  <div class="wrap">
    <div class="sec-head">
      <span class="eyebrow">Capture → crack</span>
      <h2>From handshake to result</h2>
      <p>Capture on the board, analyse on the handheld. The A35 CPU is slow for cracking, so copy to a PC or GPU for a real audit.</p>
    </div>
    <div class="flow">
      <div class="step"><h3>Capture</h3><p>Grab a WPA handshake or PMKID from your own AP into the board's SPIFFS.</p></div>
      <div class="step"><h3>Pull</h3><p>Copy the capture off the board over serial — the no-SD export path into <code>~/aio-captures</code>.</p></div>
      <div class="step"><h3>Convert</h3><p>Run <code>hcxtools</code> to turn the capture into a hash the crackers read.</p></div>
      <div class="step"><h3>Crack</h3><p>Inspect with <code>aircrack-ng</code> / <code>hashcat</code>, or <code>tshark</code> to read the packets.</p></div>
    </div>
  </div>
</section>

<!-- ============ SPECS ============ -->
<section id="specs">
  <div class="wrap">
    <div class="sec-head">
      <span class="eyebrow">Hardware</span>
      <h2>What it runs on</h2>
      <p>dArkOSRE-R36 on an R36 Ultra clone. The app behaves like the stock Options and Ports scripts: self-elevating to root, user <span class="mono">ark</span>, dialog + gptokeyb on <span class="mono">/dev/tty1</span>.</p>
    </div>
    <div class="spec-grid">
      <div class="spec"><div class="v">RK3326</div><div class="l">SoC</div><div class="s">4× Cortex-A35, Mali-G31. Around 1 GB RAM.</div></div>
      <div class="spec"><div class="v tnum">720×720</div><div class="l">Panel (R36 Ultra)</div><div class="s">Deck draws 640×480, centred and letterboxed.</div></div>
      <div class="spec"><div class="v">OTG</div><div class="l">USB-C host port</div><div class="s">Freed from the internal Wi-Fi via Wifi Toggle before the board enumerates.</div></div>
      <div class="spec"><div class="v">Port</div><div class="l">EmulationStation entry</div><div class="s">Lives in <span class="mono">/roms/ports</span>; scripts on <span class="mono">/opt</span>.</div></div>
    </div>
  </div>
</section>

<!-- ============ LEGAL ============ -->
<section style="border-bottom:0">
  <div class="wrap">
    <div class="legal">
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7"><path d="M12 2 2 21h20z"/><path d="M12 9v5M12 17h.01"/></svg>
      <div>
        <h3>For authorised testing and learning only</h3>
        <p>The radio tools — Wi-Fi capture and deauth, and the Sub-GHz and 2.4 GHz paths — are for your own equipment or explicitly authorised tests only. The attack entries ask you to confirm authorised use and accept only your own targets. Status: design stage, nothing has been run on hardware yet; device-specific points are tagged VERIFY in the docs.</p>
      </div>
    </div>
  </div>
</section>

<footer>
  <div class="wrap foot-in">
    <div>
      <div class="brand" style="margin-bottom:10px"><span class="dot"></span>AIO&nbsp;COMMANDER</div>
      <div class="mono">One app · <span style="color:var(--sig-wifi)">board → tools</span> · <span style="color:var(--sig-sub)">no board → Deck</span></div>
    </div>
    <div style="display:flex;flex-direction:column;gap:12px;align-items:flex-end">
      <span class="status-note">▲ Design stage — not yet tested on hardware</span>
      <a class="mono" href="https://github.com/SannyGrooves/r36-techtools">github.com/SannyGrooves/r36-techtools ↗</a>
    </div>
  </div>
</footer>

</body>
</html>
