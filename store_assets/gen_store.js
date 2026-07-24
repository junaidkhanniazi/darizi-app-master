/* Assan Tailor — App Store / Play Store asset generator.
   Renders pixel-exact PNGs with headless Chrome:
     - feature_graphic_1024x500.png
     - play_store/0x_*.png   (1080 x 1920)
     - app_store/0x_*.png    (1320 x 2868, inside a realistic iPhone frame)
   App UI mockups use the app's real domain (Shalwar Kameez, measurements,
   advance/due, PDF invoices, plan tiers) and the new "Stitch" branding. */
const fs = require('fs');
const path = require('path');
const { execFileSync } = require('child_process');

const DIR = __dirname;
// Path to a headless-capable Chrome/Edge. Override on non-macOS via env, e.g.
//   set CHROME=C:\Program Files\Google\Chrome\Application\chrome.exe  (Windows)
//   CHROME=/usr/bin/google-chrome  (Linux)
const CHROME = process.env.CHROME ||
  '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';
const PLAY = path.join(DIR, 'play_store');
const APP = path.join(DIR, 'app_store');
const HTML = path.join(DIR, 'html');
[PLAY, APP, HTML].forEach(d => fs.mkdirSync(d, { recursive: true }));

/* ---------- brand ---------- */
const NAVY = '#0E2A52';
const BLUE = '#1A73E8';
const BLUE_D = '#1557C0';
const BLUE_L = '#2D8BF0';
const GREEN_D = '#7FB531';
const INK = '#0F1B2D';
const MUTE = '#7A8696';
const FONT = "-apple-system,'SF Pro Display','Helvetica Neue',Arial,sans-serif";

/* ---------- small brand mark (rounded tile + needle + thread) ---------- */
function brandMark(px) {
  return `<svg width="${px}" height="${px}" viewBox="0 0 1024 1024" style="display:block">
    <defs>
      <linearGradient id="tm" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="${BLUE_L}"/><stop offset="1" stop-color="${BLUE_D}"/></linearGradient>
      <linearGradient id="sm" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#fff"/><stop offset="1" stop-color="#CBDDF4"/></linearGradient>
      <linearGradient id="thm" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#C2E472"/><stop offset="1" stop-color="${GREEN_D}"/></linearGradient>
    </defs>
    <rect width="1024" height="1024" rx="232" fill="url(#tm)"/>
    <ellipse cx="330" cy="250" rx="430" ry="320" fill="#fff" opacity="0.07"/>
    <g transform="rotate(20 512 512)">
      <path d="M300 742 C 360 560, 470 470, 510 372" fill="none" stroke="url(#thm)" stroke-width="24" stroke-linecap="round"/>
      <path d="M495 250 L529 250 L520 700 L512 742 L504 700 Z" fill="url(#sm)"/>
      <ellipse cx="512" cy="330" rx="6.5" ry="30" fill="#1C66CC"/>
      <path d="M512 296 C 512 196, 720 214, 712 350 C 706 452, 560 446, 588 344" fill="none" stroke="url(#thm)" stroke-width="24" stroke-linecap="round"/>
      <circle cx="588" cy="344" r="15" fill="${GREEN_D}"/>
    </g>
  </svg>`;
}

/* ---------- icons (stroke) ---------- */
const ic = (p, c = INK, w = 2) => `<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="${c}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round">${p}</svg>`;
const I = {
  search: c => ic('<circle cx="11" cy="11" r="7"/><path d="m21 21-4.3-4.3"/>', c),
  plus: c => ic('<path d="M12 5v14M5 12h14"/>', c),
  bell: c => ic('<path d="M6 9a6 6 0 1 1 12 0c0 5 2 6 2 6H4s2-1 2-6"/><path d="M10.5 20a2 2 0 0 0 3 0"/>', c),
  chev: c => ic('<path d="m9 6 6 6-6 6"/>', c),
  back: c => ic('<path d="m15 6-6 6 6 6"/>', c),
  phone: c => ic('<path d="M5 4h4l2 5-2.5 1.5a11 11 0 0 0 5 5L16 13l5 2v4a2 2 0 0 1-2 2A16 16 0 0 1 3 6a2 2 0 0 1 2-2"/>', c),
  cal: c => ic('<rect x="3" y="5" width="18" height="16" rx="2"/><path d="M3 9h18M8 3v4M16 3v4"/>', c),
  printer: c => ic('<path d="M6 9V3h12v6M6 18H4a2 2 0 0 1-2-2v-3a2 2 0 0 1 2-2h16a2 2 0 0 1 2 2v3a2 2 0 0 1-2 2h-2"/><rect x="6" y="14" width="12" height="7"/>', c),
  share: c => ic('<circle cx="18" cy="5" r="3"/><circle cx="6" cy="12" r="3"/><circle cx="18" cy="19" r="3"/><path d="m8.6 13.5 6.8 4M15.4 6.5 8.6 10.5"/>', c),
  check: c => ic('<path d="M20 6 9 17l-5-5"/>', c),
  ruler: c => ic('<path d="M3 9 9 3l12 12-6 6z"/><path d="M7 7l2 2M11 11l2 2M15 15l2 2"/>', c),
  user: c => ic('<circle cx="12" cy="8" r="4"/><path d="M4 20a8 8 0 0 1 16 0"/>', c),
  scissors: c => ic('<circle cx="6" cy="6" r="3"/><circle cx="6" cy="18" r="3"/><path d="M8.5 7.5 20 18M8.5 16.5 20 6"/>', c),
  wallet: c => ic('<rect x="3" y="6" width="18" height="13" rx="2"/><path d="M16 12h3M3 9h18"/>', c),
  filter: c => ic('<path d="M3 5h18l-7 8v5l-4 2v-7z"/>', c),
};

/* ---------- iOS status bar ---------- */
function statusbar() {
  return `<div class="sb">
    <div class="t">9:41</div>
    <div class="si">
      <svg width="20" height="13" viewBox="0 0 20 13"><g fill="${INK}"><rect x="0" y="8" width="3" height="5" rx="1"/><rect x="5" y="5" width="3" height="8" rx="1"/><rect x="10" y="2.5" width="3" height="10.5" rx="1"/><rect x="15" y="0" width="3" height="13" rx="1"/></g></svg>
      <svg width="18" height="13" viewBox="0 0 18 13" fill="none" stroke="${INK}" stroke-width="1.6"><path d="M1 4.5C3.2 2.4 6 1.2 9 1.2s5.8 1.2 8 3.3"/><path d="M3.6 7.2C5.1 5.8 6.9 5 9 5s3.9.8 5.4 2.2"/><path d="M6.2 9.8C7 9 8 8.6 9 8.6s2 .4 2.8 1.2"/></svg>
      <svg width="26" height="13" viewBox="0 0 26 13"><rect x="1" y="1.5" width="21" height="10" rx="3" fill="none" stroke="${INK}" stroke-opacity="0.45"/><rect x="3" y="3.5" width="16" height="6" rx="1.5" fill="${INK}"/><rect x="23.5" y="4.5" width="1.8" height="4" rx="1" fill="${INK}" fill-opacity="0.5"/></svg>
    </div>
  </div>`;
}

/* ---------- shared inner-UI CSS ---------- */
const UI_CSS = `
*{margin:0;padding:0;box-sizing:border-box}
.screen{width:390px;height:844px;background:#EEF2F8;font-family:${FONT};color:${INK};position:relative;overflow:hidden;display:flex;flex-direction:column}
.sb{height:50px;flex:0 0 50px;display:flex;align-items:center;justify-content:space-between;padding:0 26px}
.sb .t{font-weight:700;font-size:15px;letter-spacing:.3px}
.sb .si{display:flex;align-items:center;gap:6px}
.app{padding:6px 18px 8px;display:flex;align-items:center;justify-content:space-between}
.brand{display:flex;align-items:center;gap:9px}
.brand h1{font-size:18px;font-weight:800;letter-spacing:-.2px}
.brand .sb2{font-size:11.5px;color:${MUTE};font-weight:600;margin-top:1px}
.ib{width:38px;height:38px;border-radius:11px;background:#fff;display:flex;align-items:center;justify-content:center;box-shadow:0 2px 7px rgba(16,42,67,.07)}
.av{width:38px;height:38px;border-radius:50%;background:${BLUE};color:#fff;display:flex;align-items:center;justify-content:center;font-weight:700;font-size:14px}
.title{padding:2px 20px 2px;display:flex;align-items:center;gap:12px}
.title h2{font-size:21px;font-weight:800}
.tabs{display:flex;gap:8px;padding:6px 18px 12px}
.tab{padding:8px 13px;border-radius:20px;background:#fff;color:#5B6B7F;font-weight:600;font-size:12.5px;white-space:nowrap;box-shadow:0 1px 4px rgba(16,42,67,.05)}
.tab.on{background:${BLUE};color:#fff;box-shadow:0 4px 12px rgba(26,115,232,.35)}
.search{margin:0 18px 12px;height:44px;border-radius:13px;background:#fff;display:flex;align-items:center;gap:10px;padding:0 14px;color:#9AA7B6;font-weight:500;font-size:13.5px;box-shadow:0 2px 7px rgba(16,42,67,.05)}
.list{padding:0 18px;display:flex;flex-direction:column;gap:11px}
.card{background:#fff;border-radius:16px;padding:14px;box-shadow:0 5px 16px rgba(16,42,67,.06)}
.row{display:flex;align-items:center;justify-content:space-between}
.nm{font-weight:700;font-size:14.5px}
.mut{font-size:12px;color:${MUTE};font-weight:500}
.chip{padding:5px 9px;border-radius:8px;font-weight:700;font-size:10.5px;white-space:nowrap}
.amber{background:#FEF3C7;color:#B45309}.green{background:#D6F5E3;color:#067A4E}.blue{background:#E1ECFE;color:#1657CB}.red{background:#FDE3E3;color:#D23535}.grey{background:#EDF1F6;color:#5B6B7F}
.thumb{width:46px;height:46px;border-radius:12px;display:flex;align-items:center;justify-content:center;font-weight:800;font-size:16px;color:#fff;flex:0 0 46px}
.btn{height:50px;border-radius:14px;background:${BLUE};color:#fff;display:flex;align-items:center;justify-content:center;gap:8px;font-weight:700;font-size:15px;box-shadow:0 10px 24px rgba(26,115,232,.34)}
.sec{font-size:12px;font-weight:700;color:${MUTE};text-transform:uppercase;letter-spacing:.6px;margin:2px 2px 0}
.seg{display:flex;background:#E7ECF3;border-radius:13px;padding:4px;gap:4px}
.seg div{flex:1;text-align:center;padding:10px 0;border-radius:10px;font-weight:700;font-size:13px;color:#5B6B7F}
.seg div.on{background:#fff;color:${INK};box-shadow:0 2px 6px rgba(16,42,67,.10)}
.fieldlbl{font-size:11.5px;color:${MUTE};font-weight:600;margin-bottom:5px}
.fieldbox{height:46px;border-radius:12px;background:#fff;border:1.5px solid #E4EAF1;display:flex;align-items:center;justify-content:space-between;padding:0 13px;font-weight:700;font-size:15px}
.fieldbox .u{font-size:11px;color:#AAB4C0;font-weight:600}
.grid2{display:grid;grid-template-columns:1fr 1fr;gap:11px}
`;

/* ---------- header helper ---------- */
function header(title, right) {
  return `<div class="app"><div class="brand">${brandMark(34)}<div><h1>Assan Tailor</h1><div class="sb2">${title}</div></div></div><div style="display:flex;gap:10px">${right || ''}</div></div>`;
}
function navbar(title, right) {
  return `<div class="title"><div class="ib" style="box-shadow:none;background:#E9EEF5">${I.back(INK)}</div><h2>${title}</h2><div style="margin-left:auto;display:flex;gap:10px">${right || ''}</div></div>`;
}
const ib = inner => `<div class="ib">${inner}</div>`;

/* ===================================================================== */
/* SCREEN 1 — Orders dashboard                                            */
function s1() {
  const card = (col, nm, meta, ordno, due, amt, chip, urgent) => `
    <div class="card">
      <div class="row"><div style="display:flex;gap:12px;align-items:center">
        <div class="thumb" style="background:${col}">${nm.split(' ').map(x=>x[0]).join('')}</div>
        <div><div class="nm">${nm}</div><div class="mut" style="margin-top:3px">${meta} · #${ordno}</div></div>
      </div><div class="chip ${chip[1]}">${chip[0]}</div></div>
      <div class="row" style="margin-top:12px;padding-top:11px;border-top:1px solid #EFF2F7">
        <div class="mut" style="display:flex;align-items:center;gap:6px">${I.cal(MUTE)} Due ${due}${urgent?' &nbsp;<span class="chip red">Urgent</span>':''}</div>
        <div class="nm" style="font-size:15px">Rs ${amt}</div></div>
    </div>`;
  return `<div class="screen">${statusbar()}
    ${header('Workshop dashboard', ib(I.bell(INK)) + '<div class="av">AR</div>')}
    <div class="tabs">${['Pending','Ready','Completed'].map((t,i)=>`<div class="tab ${i==0?'on':''}">${t}</div>`).join('')}</div>
    <div class="search">${I.search('#9AA7B6')} Search orders...</div>
    <div class="list">
      ${card(BLUE,'Ahmed Raza','Shalwar Kameez','1042','14 Jun','4,500',['Pending','amber'],true)}
      ${card('#7C5CFC','Bilal Khan','2-pc Suit','1041','16 Jun','8,200',['Ready','green'],false)}
      ${card('#E0792B','Fatima Noor','Kurta','1039','18 Jun','2,300',['Pending','amber'],false)}
      ${card('#15A3A3','Usman Ali','Sherwani','1037','21 Jun','12,000',['Completed','blue'],false)}
    </div></div>`;
}

/* SCREEN 2 — Customers */
function s2() {
  const row = (col, nm, ph) => `
    <div class="card" style="padding:13px 14px"><div class="row">
      <div style="display:flex;gap:12px;align-items:center">
        <div class="thumb" style="background:${col}">${nm.split(' ').map(x=>x[0]).join('')}</div>
        <div><div class="nm">${nm}</div><div class="mut" style="margin-top:3px;display:flex;align-items:center;gap:5px">${I.phone(MUTE)} ${ph}</div></div></div>
      <div style="padding:8px 15px;border-radius:10px;border:1.5px solid ${BLUE};color:${BLUE};font-weight:700;font-size:12.5px">Details</div>
    </div></div>`;
  const topbar = `<div class="title" style="padding:2px 16px 10px">
      <div class="ib" style="box-shadow:none;background:#E9EEF5">${ic('<path d="M4 6h16M4 12h16M4 18h16"/>',INK)}</div>
      <h2 style="flex:1;text-align:center;font-size:20px">Customers</h2>
      <div class="ib" style="box-shadow:none;background:#E9EEF5">${I.search(INK)}</div></div>`;
  return `<div class="screen">${statusbar()}
    ${topbar}
    <div class="search">${I.search('#9AA7B6')} Search by name or phone...</div>
    <div class="list">
      ${row(BLUE,'Ahmed Raza','+92 301 2345678')}
      ${row('#7C5CFC','Ayesha Siddiqui','+92 322 9876543')}
      ${row('#E0792B','Bilal Khan','+92 333 4567890')}
      ${row('#15A3A3','Fatima Noor','+92 345 1122334')}
      ${row('#D2477E','Hamza Sheikh','+92 300 5566778')}
    </div></div>`;
}

/* SCREEN 3 — Measurements */
function s3() {
  const f = (l, v) => `<div><div class="fieldlbl">${l}</div><div class="fieldbox">${v}<span class="u">in</span></div></div>`;
  return `<div class="screen">${statusbar()}
    ${navbar('Add Measurement', `<div class="ib" style="background:${BLUE}">${I.check('#fff')}</div>`)}
    <div style="padding:10px 20px;display:flex;flex-direction:column;gap:13px;overflow:hidden">
      <div class="card" style="padding:12px;display:flex;align-items:center;gap:11px"><div class="thumb" style="background:${BLUE};width:40px;height:40px;flex:0 0 40px;border-radius:11px">AR</div>
        <div style="flex:1"><div class="nm">Ahmed Raza</div><div class="mut" style="margin-top:2px">Men · Shalwar Kameez</div></div>
        ${I.scissors(BLUE)}</div>
      <div class="sec">Measurements (inches)</div>
      <div class="grid2">
        ${f('Length','42')}${f('Shoulder','18.5')}${f('Sleeve','25')}${f('Chest','44')}
        ${f('Waist','40')}${f('Hip','46')}${f('Neck','16')}${f('Daman','26')}
      </div>
      <div class="btn">${I.ruler('#fff')} Save Measurement</div>
    </div></div>`;
}

/* SCREEN 4 — Customer detail (profile + stats + order history) */
function s4() {
  const kpi = (label, val, col) => `<div class="card" style="flex:1;padding:13px 8px;text-align:center">
    <div style="font-size:18px;font-weight:800;color:${col || INK}">${val}</div>
    <div class="mut" style="margin-top:3px;font-size:10.5px">${label}</div></div>`;
  const ord = (bar, gar, ordno, amt, status) => `<div class="card" style="padding:12px 14px"><div class="row">
    <div style="display:flex;gap:12px;align-items:center"><div style="width:4px;height:38px;border-radius:3px;background:${bar}"></div>
      <div><div class="nm">#${ordno} · ${gar}</div><div class="mut" style="margin-top:3px">${status}</div></div></div>
    <div class="nm" style="font-size:14px">Rs ${amt}</div></div></div>`;
  return `<div class="screen">${statusbar()}
    ${navbar('Ahmed Raza', '')}
    <div style="padding:2px 18px 0;display:flex;flex-direction:column;gap:12px">
      <div class="card" style="padding:18px;background:linear-gradient(135deg,${BLUE_L},${BLUE_D});color:#fff;box-shadow:0 12px 26px rgba(26,115,232,.25)">
        <div style="display:flex;gap:14px;align-items:center">
          <div style="width:56px;height:56px;border-radius:50%;background:rgba(255,255,255,.25);display:flex;align-items:center;justify-content:center;font-weight:800;font-size:22px">AR</div>
          <div><div style="font-weight:800;font-size:19px">Ahmed Raza</div>
            <div style="opacity:.92;font-size:12.5px;margin-top:5px;display:flex;align-items:center;gap:6px">${I.phone('#fff')} +92 301 2345678</div>
            <div style="opacity:.92;font-size:12.5px;margin-top:3px;display:flex;align-items:center;gap:6px">${ic('<path d="M12 21s-7-6.2-7-11a7 7 0 0 1 14 0c0 4.8-7 11-7 11"/><circle cx="12" cy="10" r="2.5"/>','#fff')} Gulberg, Lahore</div></div></div>
      </div>
      <div style="display:flex;gap:9px">${kpi('Total Orders','12')}${kpi('In Progress','3',BLUE)}${kpi('Completed','9',GREEN_D)}</div>
      <div style="display:flex;gap:9px">${kpi('Invoices','12','#7C5CFC')}${kpi('Outstanding','Rs 6.5k','#E0792B')}${kpi('Collected','Rs 39k',GREEN_D)}</div>
      <div class="btn" style="height:46px;font-size:14.5px">${I.plus('#fff')} Add New Order</div>
      <div class="sec">Order history</div>
      <div style="display:flex;flex-direction:column;gap:10px">
        ${ord('#F59E0B','Shalwar Kameez','1042','4,500','Pending')}
        ${ord(GREEN_D,'2-pc Suit','1041','8,200','Ready')}
        ${ord(BLUE,'Sherwani','1037','12,000','Completed')}
      </div>
    </div></div>`;
}

/* SCREEN 5 — Invoice / PDF */
function s5() {
  const li = (a, b, c) => `<div class="row" style="padding:9px 0;border-bottom:1px solid #F0F2F6"><div style="font-weight:600;font-size:13px">${a}</div><div class="mut">${b}</div><div class="nm" style="font-size:13px">Rs ${c}</div></div>`;
  return `<div class="screen" style="background:#E7ECF3">${statusbar()}
    ${navbar('Invoice', ib(I.printer(INK)) + ib(I.share(INK)))}
    <div style="padding:6px 20px 0">
      <div class="card" style="padding:20px">
        <div class="row" style="align-items:flex-start">
          <div style="display:flex;gap:10px;align-items:center">${brandMark(40)}<div><div style="font-weight:800;font-size:16px">Assan Tailor</div><div class="mut" style="margin-top:2px">Tailor &amp; Boutique</div></div></div>
          <div style="text-align:right"><div style="font-weight:800;color:${BLUE};font-size:14px">INV-1042</div><div class="mut" style="margin-top:2px">09 Jun 2026</div></div>
        </div>
        <div style="margin:16px 0 6px;display:flex;justify-content:space-between">
          <div><div class="mut" style="font-size:10.5px;text-transform:uppercase;letter-spacing:.5px">Billed to</div><div class="nm" style="margin-top:3px">Ahmed Raza</div><div class="mut" style="margin-top:2px">+92 301 2345678</div></div>
          <div style="text-align:right"><div class="mut" style="font-size:10.5px;text-transform:uppercase;letter-spacing:.5px">Status</div><div style="margin-top:5px"><span class="chip amber">Balance due</span></div></div>
        </div>
        <div style="margin-top:8px">
          ${li('Shalwar Kameez (stitching)','×2','3,600')}
          ${li('Premium lining','×2','600')}
          ${li('Embroidery — collar','×1','300')}
        </div>
        <div style="margin-top:10px;display:flex;flex-direction:column;gap:7px">
          <div class="row"><div class="mut">Subtotal</div><div class="nm" style="font-size:13px">Rs 4,500</div></div>
          <div class="row"><div class="mut">Advance paid</div><div class="nm" style="font-size:13px;color:${GREEN_D}">− Rs 2,000</div></div>
          <div class="row" style="margin-top:5px;padding-top:10px;border-top:2px dashed #DDE3EC"><div style="font-weight:800;font-size:15px">Total Due</div><div style="font-weight:800;font-size:18px;color:${BLUE}">Rs 2,500</div></div>
        </div>
        <div style="margin-top:14px;text-align:center;color:${MUTE};font-size:11px">Thank you for choosing Assan Tailor</div>
      </div>
    </div>
    <div style="margin-top:auto;padding:14px 20px;background:#fff;display:flex;gap:11px;box-shadow:0 -6px 18px rgba(16,42,67,.06)">
      <div class="btn" style="flex:1;background:#E9EEF5;color:${INK};box-shadow:none">${I.printer(INK)} Print</div>
      <div class="btn" style="flex:1">${I.share('#fff')} Share PDF</div>
    </div></div>`;
}

/* SCREEN 6 — Analytics (revenue) */
function s6() {
  const kc = (label, val, col) => `<div class="card" style="flex:1;padding:14px">
    <div style="width:30px;height:30px;border-radius:9px;background:${col}22;display:flex;align-items:center;justify-content:center">${I.wallet(col)}</div>
    <div style="font-size:18px;font-weight:800;margin-top:9px">${val}</div>
    <div class="mut" style="margin-top:2px;font-size:11px">${label}</div></div>`;
  const bars = [55, 72, 48, 88, 64, 96];
  const mo = ['Jan','Feb','Mar','Apr','May','Jun'];
  const chart = `<div style="display:flex;align-items:flex-end;justify-content:space-between;height:128px;gap:10px;padding-top:6px">
    ${bars.map((h,i)=>`<div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:6px;height:100%;justify-content:flex-end">
      <div style="width:100%;height:${h}%;border-radius:7px 7px 0 0;background:linear-gradient(180deg,${BLUE_L},${BLUE})"></div>
      <div class="mut" style="font-size:10px">${mo[i]}</div></div>`).join('')}</div>`;
  return `<div class="screen">${statusbar()}
    ${navbar('Analytics')}
    <div class="tabs" style="padding:2px 18px 12px">${['Revenue','Orders','Customers','Insights'].map((t,i)=>`<div class="tab ${i==0?'on':''}">${t}</div>`).join('')}</div>
    <div style="padding:0 18px;display:flex;flex-direction:column;gap:11px">
      <div style="display:flex;gap:11px">${kc('Total Revenue','Rs 142k',BLUE)}${kc('Collected','Rs 86.5k',GREEN_D)}</div>
      <div style="display:flex;gap:11px">${kc('Outstanding','Rs 23.4k','#E0792B')}${kc('This Month','Rs 48k','#7C5CFC')}</div>
      <div class="card">
        <div class="sec" style="color:${MUTE};margin-bottom:2px">Revenue by month</div>
        ${chart}
      </div>
    </div></div>`;
}

/* SCREEN 7 — Subscription plans */
function s7() {
  const plan = (nm, cust, price, sub, on, badge) => `
    <div class="card" style="padding:16px;border:2px solid ${on?BLUE:'transparent'};${on?'box-shadow:0 12px 30px rgba(26,115,232,.22)':''}">
      <div class="row"><div><div style="font-weight:800;font-size:16px">${nm}${badge?` <span class="chip blue" style="vertical-align:middle">${badge}</span>`:''}</div>
        <div class="mut" style="margin-top:4px">Up to ${cust} customers</div></div>
        <div style="text-align:right"><div style="font-weight:800;font-size:18px">${price}</div><div class="mut" style="font-size:11px">${sub}</div></div></div>
    </div>`;
  return `<div class="screen">${statusbar()}
    ${navbar('Choose Your Plan', '')}
    <div style="padding:4px 20px 0"><div class="mut" style="font-size:13.5px;line-height:1.5">Every plan unlocks all features — pick the size that fits your shop. Start free, upgrade anytime.</div></div>
    <div style="padding:14px 20px;display:flex;flex-direction:column;gap:12px">
      ${plan('Free','25','Rs 0','forever',false,'Current')}
      ${plan('Basic','50','Rs 500','/month',false,'')}
      ${plan('Standard','100','Rs 900','/month',true,'Popular')}
      ${plan('Premium','200','Rs 1,500','/month',false,'')}
      <div class="btn" style="margin-top:4px">Upgrade to Standard</div>
    </div></div>`;
}

/* ---------- screen registry ---------- */
const screens = [
  { id: '01_orders', hue: 214, head: 'Run Your Whole Shop<br><b>From One Board</b>', sub: 'Pending, ready & completed orders — all at a glance.', inner: s1 },
  { id: '02_customers', hue: 222, head: 'Your Customer Book,<br><b>Now Digital</b>', sub: 'Every client’s details, numbers and order history in your pocket.', inner: s2 },
  { id: '03_measurements', hue: 168, head: 'Digital Measurements<br><b>for Every Order</b>', sub: 'Record sizes for Men, Women & Kids — shalwar kameez, kurta, suits & more.', inner: s3 },
  { id: '04_customer', hue: 256, head: 'One Customer,<br><b>Every Order</b>', sub: 'Each client’s orders, dues and history on one profile — add a new order in a tap.', inner: s4 },
  { id: '05_invoice', hue: 206, head: 'Professional<br><b>PDF Invoices</b>', sub: 'Print or share branded receipts in a single tap.', inner: s5 },
  { id: '06_analytics', hue: 28, head: 'Know Your<br><b>Numbers</b>', sub: 'Revenue, collected and outstanding — with clear charts by month.', inner: s6 },
  { id: '07_plans', hue: 200, head: 'Start Free.<br><b>Grow at Your Pace.</b>', sub: 'Scale from 25 to 200+ customers as your shop grows.', inner: s7 },
];

/* ---------- wrappers ---------- */
function bg(hue) {
  return `<div class="wbg"></div>
    <div class="blob" style="background:hsl(${hue},85%,60%)"></div>
    <div class="blob2" style="background:hsl(${hue + 18},80%,62%)"></div>`;
}

function playDoc(s) {
  const W = 1080, H = 1920, screenW = 720, scale = screenW / 390, screenH = Math.round(844 * scale);
  const bez = 13, r = 92;
  return `<!doctype html><html><head><meta charset="utf-8"><style>${UI_CSS}
    html,body{width:${W}px;height:${H}px}
    .root{width:${W}px;height:${H}px;position:relative;overflow:hidden;font-family:${FONT}}
    .wbg{position:absolute;inset:0;background:linear-gradient(180deg,hsl(${s.hue},62%,96.5%),#fff 58%)}
    .blob{position:absolute;width:760px;height:760px;border-radius:50%;filter:blur(60px);opacity:.16;top:-260px;right:-200px}
    .blob2{position:absolute;width:520px;height:520px;border-radius:50%;filter:blur(60px);opacity:.12;bottom:120px;left:-200px}
    .cap{position:absolute;top:96px;left:0;right:0;padding:0 78px;text-align:center}
    .cap h2{font-size:66px;line-height:1.12;font-weight:800;color:${NAVY};letter-spacing:-1px}
    .cap h2 b{color:hsl(${s.hue},72%,46%)}
    .cap p{margin-top:22px;font-size:30px;line-height:1.42;color:#51617A;font-weight:500;padding:0 12px}
    .device{position:absolute;left:50%;top:430px;transform:translateX(-50%);width:${screenW + bez * 2}px;height:${screenH + bez * 2}px;background:#0b1222;border-radius:${r}px;padding:${bez}px;box-shadow:0 50px 110px rgba(14,42,82,.32),inset 0 0 0 2px rgba(255,255,255,.06)}
    .clip{width:${screenW}px;height:${screenH}px;border-radius:${r - bez}px;overflow:hidden;position:relative;background:#000}
    .screen{transform:scale(${scale});transform-origin:top left;position:absolute;top:0;left:0}
    .punch{position:absolute;top:16px;left:50%;transform:translateX(-50%);width:18px;height:18px;border-radius:50%;background:#000;z-index:6;box-shadow:0 0 0 3px rgba(0,0,0,.25)}
  </style></head><body><div class="root">${bg(s.hue)}
    <div class="cap"><h2>${s.head}</h2><p>${s.sub}</p></div>
    <div class="device"><div class="clip">${s.inner()}<div class="punch"></div></div></div>
  </div></body></html>`;
}

function appleDoc(s) {
  const W = 1320, H = 2868, screenW = 980, scale = screenW / 390, screenH = Math.round(844 * scale);
  const bez = 22, r = 150;
  const islW = Math.round(screenW * 0.30), islH = Math.round(islW * 0.295);
  const devTop = H - (screenH + bez * 2) - 70;
  return `<!doctype html><html><head><meta charset="utf-8"><style>${UI_CSS}
    html,body{width:${W}px;height:${H}px}
    .root{width:${W}px;height:${H}px;position:relative;overflow:hidden;font-family:${FONT}}
    .wbg{position:absolute;inset:0;background:linear-gradient(180deg,hsl(${s.hue},62%,96.5%),#fff 56%)}
    .blob{position:absolute;width:920px;height:920px;border-radius:50%;filter:blur(70px);opacity:.16;top:-300px;right:-220px}
    .blob2{position:absolute;width:620px;height:620px;border-radius:50%;filter:blur(70px);opacity:.12;top:200px;left:-260px}
    .cap{position:absolute;top:140px;left:0;right:0;padding:0 110px;text-align:center}
    .cap h2{font-size:90px;line-height:1.1;font-weight:800;color:${NAVY};letter-spacing:-1.6px}
    .cap h2 b{color:hsl(${s.hue},72%,46%)}
    .cap p{margin-top:30px;font-size:39px;line-height:1.4;color:#51617A;font-weight:500;padding:0 24px}
    .device{position:absolute;left:50%;top:${devTop}px;transform:translateX(-50%);width:${screenW + bez * 2}px;height:${screenH + bez * 2}px;background:linear-gradient(145deg,#2b3447,#0a0e16);border-radius:${r}px;padding:${bez}px;box-shadow:0 60px 130px rgba(14,42,82,.34)}
    .clip{width:${screenW}px;height:${screenH}px;border-radius:${r - bez}px;overflow:hidden;position:relative;background:#000}
    .screen{transform:scale(${scale});transform-origin:top left;position:absolute;top:0;left:0}
    .island{position:absolute;top:20px;left:50%;transform:translateX(-50%);width:${islW}px;height:${islH}px;background:#000;border-radius:${islH}px;z-index:6}
    .island:after{content:'';position:absolute;right:18px;top:50%;transform:translateY(-50%);width:14px;height:14px;border-radius:50%;background:#0b1a2e;box-shadow:inset 0 0 4px rgba(80,120,180,.5)}
  </style></head><body><div class="root">${bg(s.hue)}
    <div class="cap"><h2>${s.head}</h2><p>${s.sub}</p></div>
    <div class="device"><div class="clip">${s.inner()}<div class="island"></div></div></div>
  </div></body></html>`;
}

/* ---------- feature graphic 1024x500 ---------- */
function featureDoc() {
  const W = 1024, H = 500, screenW = 250, scale = screenW / 390, screenH = Math.round(844 * scale);
  return `<!doctype html><html><head><meta charset="utf-8"><style>${UI_CSS}
    html,body{width:${W}px;height:${H}px}
    .root{width:${W}px;height:${H}px;position:relative;overflow:hidden;font-family:${FONT};background:linear-gradient(125deg,${BLUE_L} 0%,${BLUE} 42%,${BLUE_D} 100%)}
    .g1{position:absolute;width:560px;height:560px;border-radius:50%;background:#fff;opacity:.08;filter:blur(20px);top:-200px;left:-120px}
    .g2{position:absolute;width:460px;height:460px;border-radius:50%;background:${GREEN_D};opacity:.18;filter:blur(60px);bottom:-220px;left:380px}
    .left{position:absolute;left:74px;top:0;height:${H}px;width:560px;display:flex;flex-direction:column;justify-content:center}
    .brow{display:flex;align-items:center;gap:20px}
    .brow .mk{width:96px;height:96px;border-radius:24px;overflow:hidden;box-shadow:0 14px 30px rgba(4,18,46,.35)}
    .brow h1{font-size:62px;font-weight:900;color:#fff;letter-spacing:-1px}
    .brow .tl{font-size:21px;font-weight:700;letter-spacing:9px;color:#CFE0Fb;margin-top:4px}
    .tag{margin-top:26px;font-size:30px;font-weight:600;color:#EaF1FE;line-height:1.32;max-width:520px}
    .chips{margin-top:26px;display:flex;gap:13px}
    .chips span{padding:11px 20px;border-radius:30px;background:rgba(255,255,255,.16);color:#fff;font-weight:700;font-size:19px;border:1px solid rgba(255,255,255,.25)}
    .phone{position:absolute;right:62px;top:50%;transform:translateY(-50%) rotate(-9deg);width:${screenW}px;height:${screenH}px;border-radius:46px;background:#0b1222;padding:9px;box-shadow:0 40px 90px rgba(4,18,46,.45)}
    .phone .clip{width:${screenW - 18}px;height:${screenH - 18}px;border-radius:38px;overflow:hidden;position:relative;background:#000}
    .phone .screen{transform:scale(${(screenW - 18) / 390});transform-origin:top left;position:absolute;top:0;left:0}
    .phone .nn{position:absolute;top:9px;left:50%;transform:translateX(-50%);width:74px;height:20px;background:#000;border-radius:12px;z-index:6}
  </style></head><body><div class="root">
    <div class="g1"></div><div class="g2"></div>
    <div class="left">
      <div class="brow"><div class="mk">${brandMark(96)}</div><div><h1>Assan Tailor</h1><div class="tl">TAILOR · BOUTIQUE</div></div></div>
      <div class="tag">Tailor-shop management, made simple — orders, measurements, invoices & payments in one app.</div>
      <div class="chips"><span>Orders</span><span>Measurements</span><span>PDF Invoices</span></div>
    </div>
    <div class="phone"><div class="clip">${s1()}<div class="nn"></div></div></div>
  </div></body></html>`;
}

/* ---------- render ---------- */
function render(html, out, w, h) {
  const tmp = path.join(HTML, '_tmp.html');
  fs.writeFileSync(tmp, html);
  // Build a cross-platform file:// URL (Windows needs forward slashes + ///).
  const fileUrl = 'file:///' + tmp.replace(/\\/g, '/');
  execFileSync(CHROME, ['--headless', '--disable-gpu', '--no-sandbox', '--hide-scrollbars',
    '--force-device-scale-factor=1', `--screenshot=${out}`, `--window-size=${w},${h}`,
    '--default-background-color=00000000', fileUrl], { stdio: 'ignore' });
}

// feature graphic
const fdoc = featureDoc();
fs.writeFileSync(path.join(HTML, 'feature.html'), fdoc);
render(fdoc, path.join(DIR, 'feature_graphic_1024x500.png'), 1024, 500);

// store screenshots
for (const s of screens) {
  const p = playDoc(s), a = appleDoc(s);
  fs.writeFileSync(path.join(HTML, `play_${s.id}.html`), p);
  fs.writeFileSync(path.join(HTML, `apple_${s.id}.html`), a);
  render(p, path.join(PLAY, `${s.id}.png`), 1080, 1920);
  render(a, path.join(APP, `${s.id}.png`), 1320, 2868);
}
console.log('store assets generated');
