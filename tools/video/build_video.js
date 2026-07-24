/* TailorBook — build a real MP4 product demo from the actual app screenshots.
   - Frames: store_assets/play_store/*.png (real UI, captions already baked in)
   - Intro/outro brand cards rendered with headless Chrome
   - Voiceover via Windows built-in TTS (System.Speech) -> per-scene WAVs
   - Assembled with ffmpeg (ffmpeg-static): slow zoom + fades, then concat
   Output: store_assets/tailorbook_demo.mp4                                   */

const fs = require('fs');
const path = require('path');
const { spawnSync, execFileSync } = require('child_process');
const FFMPEG = require('ffmpeg-static');

const ROOT = path.resolve(__dirname, '..', '..');
const FRAMES = path.join(ROOT, 'store_assets', 'play_store');
const WORK = path.join(__dirname, 'work');
const OUT = path.join(ROOT, 'store_assets', 'tailorbook_demo.mp4');
const CHROME = process.env.CHROME ||
  'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe';
fs.mkdirSync(WORK, { recursive: true });

const BLUE = '#1A73E8', BLUE_D = '#1558B0', NAVY = '#0E2A52';

// ---- scenes (VO text avoids apostrophes to keep PowerShell quoting simple) --
const scenes = [
  { card: 'intro', vo: 'Meet TailorBook. Run your entire tailoring shop from your phone.' },
  { img: '01_orders.png', vo: 'Your workshop on one board. Every order, pending, ready, or completed, at a glance.' },
  { img: '02_customers.png', vo: 'Keep a digital customer book, and find anyone by name or phone.' },
  { img: '04_customer.png', vo: 'Open a customer to see their orders, dues, and full history, and add a new order in a tap.' },
  { img: '03_measurements.png', vo: 'Record measurements for men, women, and kids, then set the advance and the delivery date.' },
  { img: '05_invoice.png', vo: 'Generate a branded P D F invoice with your shop logo, and share it on WhatsApp in one tap.' },
  { img: '06_analytics.png', vo: 'Know your numbers. Revenue, collected, and outstanding, with clear charts by month.' },
  { img: '07_plans.png', vo: 'Start free with twenty five customers, and grow as your shop grows.' },
  { card: 'outro', vo: 'TailorBook. Your whole tailoring business, organized.' },
];

// ---- render a 1080x1920 brand card with Chrome ------------------------------
function renderCard(kind, file) {
  const title = 'TailorBook';
  const sub = kind === 'intro'
    ? 'Tailoring shop management, made simple'
    : 'Orders · Customers · Measurements · Invoices';
  const html = `<!doctype html><html><head><meta charset="utf-8"><style>
    *{margin:0;box-sizing:border-box}
    html,body{width:1080px;height:1920px}
    .r{width:1080px;height:1920px;background:linear-gradient(160deg,${BLUE} 0%,${BLUE_D} 100%);
       display:flex;flex-direction:column;align-items:center;justify-content:center;
       font-family:'Segoe UI',Arial,sans-serif;color:#fff;position:relative;overflow:hidden}
    .g{position:absolute;width:900px;height:900px;border-radius:50%;background:#fff;opacity:.07;top:-260px;right:-220px}
    .mk{width:200px;height:200px;border-radius:52px;background:rgba(255,255,255,.14);
        display:flex;align-items:center;justify-content:center;margin-bottom:44px;
        box-shadow:0 30px 70px rgba(4,18,46,.35)}
    .mk svg{width:120px;height:120px}
    h1{font-size:104px;font-weight:800;letter-spacing:-2px}
    p{margin-top:22px;font-size:38px;font-weight:500;color:#EAF1FE;text-align:center;padding:0 90px}
    .tl{margin-top:14px;font-size:22px;letter-spacing:10px;color:#CFE0FB;font-weight:700}
  </style></head><body><div class="r"><div class="g"></div>
    <div class="mk"><svg viewBox="0 0 1024 1024"><g transform="rotate(20 512 512)">
      <path d="M300 742 C 360 560, 470 470, 510 372" fill="none" stroke="#C2E472" stroke-width="30" stroke-linecap="round"/>
      <path d="M495 250 L529 250 L520 700 L512 742 L504 700 Z" fill="#fff"/>
      <ellipse cx="512" cy="330" rx="7" ry="32" fill="#1C66CC"/>
      <path d="M512 296 C 512 196, 720 214, 712 350 C 706 452, 560 446, 588 344" fill="none" stroke="#C2E472" stroke-width="30" stroke-linecap="round"/>
    </g></svg></div>
    <h1>${title}</h1><div class="tl">TAILOR · BOUTIQUE</div><p>${sub}</p>
  </div></body></html>`;
  const htmlPath = path.join(WORK, `${kind}.html`);
  fs.writeFileSync(htmlPath, html);
  execFileSync(CHROME, ['--headless', '--disable-gpu', '--no-sandbox', '--hide-scrollbars',
    '--force-device-scale-factor=1', `--screenshot=${file}`, '--window-size=1080,1920',
    'file:///' + htmlPath.replace(/\\/g, '/')], { stdio: 'ignore' });
}

// ---- TTS one WAV via System.Speech ------------------------------------------
function tts(text, wav) {
  const txt = path.join(WORK, path.basename(wav) + '.txt');
  fs.writeFileSync(txt, text, 'utf8');
  const ps = `Add-Type -AssemblyName System.Speech; ` +
    `$t=Get-Content -Raw -Encoding UTF8 -Path '${txt.replace(/\\/g, '\\\\')}'; ` +
    `$s=New-Object System.Speech.Synthesis.SpeechSynthesizer; $s.Rate=1; ` +
    `$s.SetOutputToWaveFile('${wav.replace(/\\/g, '\\\\')}'); $s.Speak($t); $s.Dispose();`;
  const r = spawnSync('powershell.exe', ['-NoProfile', '-Command', ps], { stdio: 'ignore' });
  return r.status === 0 && fs.existsSync(wav) && fs.statSync(wav).size > 1000;
}

// ---- probe WAV duration (seconds) via ffmpeg --------------------------------
function wavDuration(wav) {
  const r = spawnSync(FFMPEG, ['-i', wav], { encoding: 'utf8' });
  const m = /Duration:\s*(\d+):(\d+):(\d+\.\d+)/.exec(r.stderr || '');
  if (!m) return null;
  return (+m[1]) * 3600 + (+m[2]) * 60 + parseFloat(m[3]);
}

// ---- build one segment ------------------------------------------------------
function segment(img, wav, dur, out) {
  const frames = Math.round(dur * 30);
  const vf = `scale=1080:1920:force_original_aspect_ratio=decrease,` +
    `pad=1080:1920:(ow-iw)/2:(oh-ih)/2:color=0x0E2A52,` +
    `zoompan=z='min(zoom+0.0007,1.10)':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d=${frames}:s=1080x1920:fps=30,` +
    `fade=t=in:st=0:d=0.4,fade=t=out:st=${(dur - 0.4).toFixed(2)}:d=0.4,format=yuv420p`;
  const args = ['-y', '-loop', '1', '-i', img];
  if (wav) args.push('-i', wav);
  args.push('-filter_complex', `[0:v]${vf}[v]`, '-map', '[v]');
  if (wav) args.push('-map', '1:a', '-c:a', 'aac', '-b:a', '160k');
  args.push('-c:v', 'libx264', '-preset', 'veryfast', '-crf', '20',
    '-pix_fmt', 'yuv420p', '-r', '30', '-t', dur.toFixed(2), out);
  execFileSync(FFMPEG, args, { stdio: 'ignore' });
}

// ---- run --------------------------------------------------------------------
console.log('Rendering brand cards...');
const introPng = path.join(WORK, 'intro.png');
const outroPng = path.join(WORK, 'outro.png');
renderCard('intro', introPng);
renderCard('outro', outroPng);

console.log('Generating voiceover (Windows TTS)...');
let withAudio = true;
const durs = [];
scenes.forEach((s, i) => {
  const wav = path.join(WORK, `vo_${i}.wav`);
  s.wav = tts(s.vo, wav) ? wav : null;
  if (!s.wav) withAudio = false;
  const d = s.wav ? wavDuration(s.wav) : null;
  durs[i] = d ? Math.max(3.2, d + 0.9) : 6.5;
});
if (!withAudio) console.log('  TTS unavailable -> building a silent captioned video.');

console.log('Building segments...');
const list = [];
scenes.forEach((s, i) => {
  const img = s.card ? (s.card === 'intro' ? introPng : outroPng)
    : path.join(FRAMES, s.img);
  const seg = path.join(WORK, `seg_${i}.mp4`);
  segment(img, withAudio ? s.wav : null, durs[i], seg);
  list.push(`file '${seg.replace(/\\/g, '/')}'`);
  console.log(`  scene ${i + 1}/${scenes.length}  (${durs[i].toFixed(1)}s)`);
});

const listFile = path.join(WORK, 'list.txt');
fs.writeFileSync(listFile, list.join('\n'));
console.log('Concatenating -> ' + OUT);
execFileSync(FFMPEG, ['-y', '-f', 'concat', '-safe', '0', '-i', listFile, '-c', 'copy', OUT],
  { stdio: 'ignore' });

const total = durs.reduce((a, b) => a + b, 0);
console.log(`\nDONE  ${OUT}  (~${total.toFixed(0)}s, ${withAudio ? 'with voiceover' : 'silent'})`);
