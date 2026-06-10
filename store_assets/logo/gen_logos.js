/* Assan Tailor — logo concept generator.
   Designs 3 on-brand rounded-tile app marks as vector SVG, renders pixel-exact
   PNGs + a comparison sheet via headless Chrome. */
const fs = require('fs');
const path = require('path');
const { execFileSync } = require('child_process');

const DIR = __dirname;
const CHROME = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';

/* ---- brand palette ---- */
const NAVY = '#0E2A52';
const NAVY2 = '#14315E';
const BLUE = '#1A73E8';
const BLUE_D = '#1557C0';
const BLUE_L = '#2D8BF0';
const GREEN = '#A6D24B';
const GREEN_D = '#7FB531';

const R = 232; // corner radius on 1024 tile (~22.6%, iOS-like)

/* ======================================================================
   Concept A — "Stitch" : clean blue tile, single white needle, green
   thread looping into a leaf, stitch baseline. Minimal & modern.
   ====================================================================== */
function conceptA() {
  return `
  <defs>
    <linearGradient id="A_tile" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="${BLUE_L}"/><stop offset="1" stop-color="${BLUE_D}"/>
    </linearGradient>
    <linearGradient id="A_steel" x1="0" y1="0" x2="1" y2="0">
      <stop offset="0" stop-color="#FFFFFF"/><stop offset="1" stop-color="#CBDDF4"/>
    </linearGradient>
    <linearGradient id="A_thread" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="#C2E472"/><stop offset="1" stop-color="${GREEN_D}"/>
    </linearGradient>
  </defs>
  <rect width="1024" height="1024" rx="${R}" fill="url(#A_tile)"/>
  <ellipse cx="330" cy="250" rx="430" ry="320" fill="#FFFFFF" opacity="0.07"/>
  <g transform="rotate(20 512 512)">
    <!-- thread: approach up to the eye (behind needle) -->
    <path d="M300 742 C 360 560, 470 470, 510 372" fill="none"
          stroke="url(#A_thread)" stroke-width="24" stroke-linecap="round"/>
    <!-- needle blade -->
    <path d="M495 250 L529 250 L520 700 L512 742 L504 700 Z" fill="url(#A_steel)"/>
    <!-- eye -->
    <ellipse cx="512" cy="330" rx="6.5" ry="30" fill="#1C66CC"/>
    <!-- thread: clean single loop above the eye (in front) -->
    <path d="M512 296 C 512 196, 720 214, 712 350 C 706 452, 560 446, 588 344"
          fill="none" stroke="url(#A_thread)" stroke-width="24" stroke-linecap="round"/>
    <circle cx="588" cy="344" r="15" fill="${GREEN_D}"/>
  </g>
  <!-- stitch baseline -->
  <g stroke="#FFFFFF" stroke-width="16" stroke-linecap="round" opacity="0.9">
    <line x1="252" y1="812" x2="320" y2="812"/>
    <line x1="358" y1="812" x2="426" y2="812"/>
    <line x1="464" y1="812" x2="532" y2="812"/>
    <line x1="570" y1="812" x2="638" y2="812"/>
    <line x1="676" y1="812" x2="744" y2="812"/>
  </g>`;
}

/* ======================================================================
   Concept B — "A Monogram" : navy tile, bold white "A" whose right stroke
   is a needle (eye + green thread crossbar). Distinctive, ties to "Assan".
   ====================================================================== */
function conceptB() {
  return `
  <defs>
    <linearGradient id="B_tile" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="#1B406F"/><stop offset="1" stop-color="${NAVY}"/>
    </linearGradient>
    <linearGradient id="B_steel" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="#FFFFFF"/><stop offset="1" stop-color="#C7D7EE"/>
    </linearGradient>
    <linearGradient id="B_thread" x1="0" y1="0" x2="1" y2="0">
      <stop offset="0" stop-color="#C2E472"/><stop offset="1" stop-color="${GREEN_D}"/>
    </linearGradient>
  </defs>
  <rect width="1024" height="1024" rx="${R}" fill="url(#B_tile)"/>
  <ellipse cx="700" cy="240" rx="430" ry="320" fill="#FFFFFF" opacity="0.06"/>
  <!-- the "A": two legs meeting at a sharp apex -->
  <path d="M326 808 L512 212 L698 808" fill="none" stroke="url(#B_steel)"
        stroke-width="76" stroke-linejoin="miter" stroke-linecap="round"/>
  <!-- needle eye at the apex -->
  <ellipse cx="512" cy="312" rx="9" ry="34" fill="${NAVY}"/>
  <!-- green thread crossbar -->
  <path d="M398 602 C 470 568, 556 568, 626 602" fill="none"
        stroke="url(#B_thread)" stroke-width="46" stroke-linecap="round"/>
  <circle cx="626" cy="602" r="23" fill="${GREEN_D}"/>
  <!-- thread tail flicking off the needle eye -->
  <path d="M512 268 C 566 214, 470 178, 432 150" fill="none"
        stroke="url(#B_thread)" stroke-width="22" stroke-linecap="round"/>`;
}

/* ======================================================================
   Concept C — "Heritage" : closest evolution of the current mark — navy
   folded-fabric panel, lime-green leaf, layered blue waves, white needle.
   ====================================================================== */
function conceptC() {
  return `
  <defs>
    <linearGradient id="C_tile" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="#F4F8FF"/><stop offset="1" stop-color="#E5EEFb"/>
    </linearGradient>
    <linearGradient id="C_navy" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="${NAVY2}"/><stop offset="1" stop-color="${NAVY}"/>
    </linearGradient>
    <linearGradient id="C_leaf" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="#BCE066"/><stop offset="1" stop-color="${GREEN_D}"/>
    </linearGradient>
    <linearGradient id="C_wave" x1="0" y1="0" x2="1" y2="0">
      <stop offset="0" stop-color="${BLUE_L}"/><stop offset="1" stop-color="${BLUE_D}"/>
    </linearGradient>
    <linearGradient id="C_steel" x1="0" y1="0" x2="1" y2="0">
      <stop offset="0" stop-color="#FFFFFF"/><stop offset="1" stop-color="#D7E4F5"/>
    </linearGradient>
    <clipPath id="C_clip"><rect width="1024" height="1024" rx="${R}"/></clipPath>
    <mask id="C_needleMask">
      <rect width="1024" height="1024" fill="black"/>
      <g transform="rotate(30 512 512)">
        <path d="M520 250 L536 276 L527 700 L520 736 L513 700 L504 276 Z" fill="white"/>
        <ellipse cx="520" cy="330" rx="7" ry="28" fill="black"/>
      </g>
    </mask>
  </defs>
  <rect width="1024" height="1024" rx="${R}" fill="url(#C_tile)"/>
  <g clip-path="url(#C_clip)">
    <!-- navy folded-fabric panel (left) -->
    <path d="M120 150 L470 150 L470 700 L300 600 L120 700 Z" fill="url(#C_navy)"/>
    <path d="M470 150 L470 700 L300 600 Z" fill="#0A2247" opacity="0.5"/>
    <!-- lime-green leaf (right) -->
    <path d="M560 150 C 820 170, 904 470, 700 700 C 560 560, 540 320, 560 150 Z" fill="url(#C_leaf)"/>
    <path d="M560 150 C 612 360, 640 560, 700 700" fill="none" stroke="#FFFFFF" stroke-width="10" opacity="0.45"/>
    <!-- layered blue waves (bottom) -->
    <path d="M0 760 C 250 690, 760 690, 1024 760 L1024 1024 L0 1024 Z" fill="url(#C_wave)"/>
    <path d="M0 832 C 280 770, 760 770, 1024 832 L1024 1024 L0 1024 Z" fill="${NAVY}" opacity="0.85"/>
    <!-- needle: navy drop edge for contrast, then steel blade on top -->
    <g transform="rotate(30 512 512)">
      <path d="M520 250 L536 276 L527 700 L520 736 L513 700 L504 276 Z"
            fill="#0A2247" opacity="0.35" transform="translate(7 7)"/>
    </g>
    <rect width="1024" height="1024" fill="url(#C_steel)" mask="url(#C_needleMask)"/>
    <g transform="rotate(30 512 512)"><ellipse cx="520" cy="330" rx="6" ry="26" fill="#26456F"/></g>
  </g>
  <rect x="6" y="6" width="1012" height="1012" rx="${R - 6}" fill="none" stroke="${NAVY}" stroke-opacity="0.10" stroke-width="6"/>`;
}

const CONCEPTS = {
  A: { name: 'Stitch', svg: conceptA, wordmarkOnDark: true },
  B: { name: 'A-Monogram', svg: conceptB, wordmarkOnDark: true },
  C: { name: 'Heritage', svg: conceptC, wordmarkOnDark: false },
};

/* full-tile svg doc */
function tileSVG(key) {
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" width="1024" height="1024">${CONCEPTS[key].svg()}</svg>`;
}

/* wordmark lockup (mark on top, ASSAN TAILOR below) as an html block */
function wordmark(size, dark) {
  const navy = dark ? '#FFFFFF' : NAVY;
  const tcol = dark ? '#BBD0EE' : BLUE;
  return `
  <div style="font-family:'SF Pro Display','Helvetica Neue',Arial,sans-serif;text-align:center;line-height:1">
    <div style="font-weight:900;letter-spacing:${size*0.02}px;font-size:${size}px;color:${navy}">ASSAN</div>
    <div style="display:flex;align-items:center;justify-content:center;gap:${size*0.18}px;margin-top:${size*0.10}px">
      <span style="width:${size*0.55}px;height:${Math.max(2,size*0.05)}px;background:${tcol};border-radius:9px"></span>
      <span style="font-weight:800;letter-spacing:${size*0.28}px;font-size:${size*0.52}px;color:${tcol};padding-left:${size*0.28}px">TAILOR</span>
      <span style="width:${size*0.55}px;height:${Math.max(2,size*0.05)}px;background:${tcol};border-radius:9px"></span>
    </div>
  </div>`;
}

/* ---- write individual concept tiles ---- */
for (const k of Object.keys(CONCEPTS)) {
  fs.writeFileSync(path.join(DIR, `concept_${k}.svg`), tileSVG(k));
}

/* ---- comparison sheet ---- */
function card(key) {
  const c = CONCEPTS[key];
  return `
  <div class="card">
    <div class="tag">Concept ${key} · ${c.name}</div>
    <div class="rowwrap">
      <div class="cell light">
        <div class="ic big">${tileSVG(key)}</div>
        <div class="lk">${wordmark(38, false)}</div>
      </div>
      <div class="cell dark">
        <div class="ic big">${tileSVG(key)}</div>
        <div class="lk">${wordmark(38, true)}</div>
      </div>
      <div class="cell light">
        <div class="ic sm">${tileSVG(key)}</div>
        <div class="ic xs">${tileSVG(key)}</div>
        <div class="hint">launcher sizes</div>
      </div>
    </div>
  </div>`;
}

const sheet = `<!doctype html><html><head><meta charset="utf-8"><style>
*{margin:0;padding:0;box-sizing:border-box}
html,body{width:1600px;height:1500px;background:#EEF2F8;font-family:'SF Pro Display','Helvetica Neue',Arial,sans-serif}
.wrap{padding:46px 54px}
.h{font-size:40px;font-weight:900;color:${NAVY}}
.s{font-size:20px;color:#5B6B7F;margin:8px 0 30px}
.card{background:#fff;border-radius:26px;padding:26px 30px;margin-bottom:26px;box-shadow:0 10px 30px rgba(16,42,67,.08)}
.tag{font-size:23px;font-weight:800;color:${BLUE};margin-bottom:18px}
.rowwrap{display:flex;gap:24px}
.cell{flex:1;border-radius:18px;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:20px;padding:26px}
.cell.light{background:#F4F7FC}
.cell.dark{background:${NAVY}}
.ic svg{display:block}
.ic.big svg{width:210px;height:210px;border-radius:46px;box-shadow:0 10px 24px rgba(16,42,67,.18)}
.ic.sm svg{width:120px;height:120px;border-radius:27px;box-shadow:0 6px 16px rgba(16,42,67,.18)}
.ic.xs svg{width:64px;height:64px;border-radius:15px;box-shadow:0 4px 10px rgba(16,42,67,.18)}
.cell.light:last-child{flex-direction:row;gap:26px}
.hint{font-size:15px;color:#8A97A8;align-self:center}
</style></head><body><div class="wrap">
<div class="h">Assan Tailor — new logo concepts</div>
<div class="s">Same DNA as today: rounded tile · needle &amp; thread · navy + blue + lime-green. Shown on light, on dark, and at launcher sizes.</div>
${card('A')}${card('B')}${card('C')}
</div></body></html>`;
fs.writeFileSync(path.join(DIR, 'sheet.html'), sheet);

/* ---- render ---- */
function render(htmlOrSvgPath, out, w, h) {
  execFileSync(CHROME, ['--headless', '--disable-gpu', '--no-sandbox', '--hide-scrollbars',
    '--force-device-scale-factor=1', `--screenshot=${out}`, `--window-size=${w},${h}`,
    '--default-background-color=00000000', 'file://' + htmlOrSvgPath], { stdio: 'ignore' });
}

render(path.join(DIR, 'sheet.html'), path.join(DIR, 'concepts_sheet.png'), 1600, 1500);
for (const k of Object.keys(CONCEPTS)) {
  render(path.join(DIR, `concept_${k}.svg`), path.join(DIR, `concept_${k}.png`), 1024, 1024);
}
console.log('done');
