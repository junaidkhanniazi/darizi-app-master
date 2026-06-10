/* Finalize the chosen "Stitch" logo into shippable assets:
   - app_icon.png            1024² full-bleed gradient tile (launcher source)
   - app_icon_foreground.png 1024² white mark on transparent (adaptive fg)
   - logo.png                816×1224 lockup (mark + ASSAN TAILOR) for in-app  */
const fs = require('fs');
const path = require('path');
const { execFileSync } = require('child_process');

const DIR = __dirname;
const ASSETS = path.join(DIR, '..', '..', 'assets', 'images');
const CHROME = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';

const NAVY = '#0E2A52';
const BLUE = '#1A73E8';
const BLUE_D = '#1557C0';
const BLUE_L = '#2D8BF0';
const GREEN_D = '#7FB531';
const ADAPT_BG = '#1457C0';   // android adaptive background (flat brand blue)
const R = 232;

/* Stitch mark elements (needle + green thread loop + stitch baseline), authored
   in the 1024 tile space. eyeFill simulates the needle-eye hole. */
function markContent(eyeFill, withStitch = true) {
  return `
  <g transform="rotate(20 512 512)">
    <path d="M300 742 C 360 560, 470 470, 510 372" fill="none"
          stroke="url(#thread)" stroke-width="24" stroke-linecap="round"/>
    <path d="M495 250 L529 250 L520 700 L512 742 L504 700 Z" fill="url(#steel)"/>
    <ellipse cx="512" cy="330" rx="6.5" ry="30" fill="${eyeFill}"/>
    <path d="M512 296 C 512 196, 720 214, 712 350 C 706 452, 560 446, 588 344"
          fill="none" stroke="url(#thread)" stroke-width="24" stroke-linecap="round"/>
    <circle cx="588" cy="344" r="15" fill="${GREEN_D}"/>
  </g>
  ${withStitch ? `<g stroke="#FFFFFF" stroke-width="16" stroke-linecap="round" opacity="0.9">
    <line x1="252" y1="812" x2="320" y2="812"/><line x1="358" y1="812" x2="426" y2="812"/>
    <line x1="464" y1="812" x2="532" y2="812"/><line x1="570" y1="812" x2="638" y2="812"/>
    <line x1="676" y1="812" x2="744" y2="812"/></g>` : ''}`;
}

const DEFS = (steelTo = '#CBDDF4') => `
  <defs>
    <linearGradient id="tile" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="${BLUE_L}"/><stop offset="1" stop-color="${BLUE_D}"/>
    </linearGradient>
    <linearGradient id="steel" x1="0" y1="0" x2="1" y2="0">
      <stop offset="0" stop-color="#FFFFFF"/><stop offset="1" stop-color="${steelTo}"/>
    </linearGradient>
    <linearGradient id="thread" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="#C2E472"/><stop offset="1" stop-color="${GREEN_D}"/>
    </linearGradient>
  </defs>`;

/* tile icon, parameterised corner radius.
   radius 0 = full-bleed opaque square (launcher source; OS applies its own mask).
   radius R = rounded tile (used inside the in-app lockup). */
const tileSvg = (radius) => `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" width="1024" height="1024">
  ${DEFS()}
  <rect width="1024" height="1024" rx="${radius}" fill="url(#tile)"/>
  <ellipse cx="330" cy="250" rx="430" ry="320" fill="#FFFFFF" opacity="0.07"/>
  ${markContent('#1C66CC')}
</svg>`;
const tileIconSquare = tileSvg(0);   // launcher source (iOS/Android mask it)
const tileIcon = tileSvg(R);         // rounded, for the lockup

/* adaptive foreground: white mark only, scaled to safe zone, on transparent.
   eye filled with the adaptive background colour so it reads as a hole. */
const fg = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" width="1024" height="1024">
  ${DEFS('#E4EEFA')}
  <g transform="translate(512 512) scale(1.18) translate(-500 -520)">
    ${markContent(ADAPT_BG)}
  </g>
</svg>`;

fs.writeFileSync(path.join(DIR, 'app_icon.svg'), tileIconSquare);
fs.writeFileSync(path.join(DIR, 'app_icon_foreground.svg'), fg);

/* lockup: tile + ASSAN TAILOR wordmark, 816x1224 transparent */
const lockup = `<!doctype html><html><head><meta charset="utf-8"><style>
*{margin:0;padding:0;box-sizing:border-box}
html,body{width:816px;height:1224px;background:transparent;
  font-family:'SF Pro Display','Helvetica Neue',Arial,sans-serif}
.wrap{width:816px;height:1224px;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:56px}
.tile{width:560px;height:560px}
.tile svg{width:560px;height:560px}
.an{font-weight:900;letter-spacing:9px;font-size:118px;color:${NAVY};line-height:1}
.tl{display:flex;align-items:center;justify-content:center;gap:22px;margin-top:26px}
.tl .ln{width:78px;height:7px;background:${BLUE};border-radius:9px}
.tl .tx{font-weight:800;letter-spacing:24px;font-size:58px;color:${BLUE};padding-left:24px}
</style></head><body><div class="wrap">
  <div class="tile">${tileIcon}</div>
  <div>
    <div class="an">ASSAN</div>
    <div class="tl"><span class="ln"></span><span class="tx">TAILOR</span><span class="ln"></span></div>
  </div>
</div></body></html>`;
fs.writeFileSync(path.join(DIR, 'lockup.html'), lockup);

function render(src, out, w, h) {
  execFileSync(CHROME, ['--headless', '--disable-gpu', '--no-sandbox', '--hide-scrollbars',
    '--force-device-scale-factor=1', `--screenshot=${out}`, `--window-size=${w},${h}`,
    '--default-background-color=00000000', 'file://' + src], { stdio: 'ignore' });
}

render(path.join(DIR, 'app_icon.svg'), path.join(ASSETS, 'app_icon.png'), 1024, 1024);
render(path.join(DIR, 'app_icon_foreground.svg'), path.join(ASSETS, 'app_icon_foreground.png'), 1024, 1024);
render(path.join(DIR, 'lockup.html'), path.join(ASSETS, 'logo.png'), 816, 1224);
console.log('assets written to', ASSETS);
