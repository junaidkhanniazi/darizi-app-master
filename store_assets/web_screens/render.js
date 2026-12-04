// Renders every mobile-*.html (390x844 @2.5) in this folder with headless Chrome:
//   png/<name>.png                         full-size screenshot (975x2110), for store use
//   site/public/screenshots/<name>.webp    640px wide copy the landing page serves (needs Python + Pillow)
// Usage: node render.js [filter]   e.g. node render.js dashboard
const { execFileSync } = require('child_process');
const fs = require('fs');
const path = require('path');

const CHROME = 'C:/Program Files/Google/Chrome/Application/chrome.exe';
const PNG = path.join(__dirname, 'png');
const WEB = path.resolve(__dirname, '../../site/public/screenshots');
const WEB_WIDTH = 640; // keep in sync with SHOT in site/src/components/Phone.tsx
const filter = process.argv[2] || '';
fs.mkdirSync(PNG, { recursive: true });
fs.mkdirSync(WEB, { recursive: true });

const pages = fs.readdirSync(__dirname)
  .filter((f) => /^mobile-.*\.html$/.test(f) && f.includes(filter));

const pairs = [];
for (const f of pages) {
  const png = path.join(PNG, f.replace(/\.html$/, '.png'));
  execFileSync(CHROME, [
    '--headless=new', '--hide-scrollbars', '--disable-gpu',
    '--window-size=390,844', '--force-device-scale-factor=2.5',
    '--virtual-time-budget=8000', `--screenshot=${png}`,
    'file:///' + path.join(__dirname, f).replace(/\\/g, '/'),
  ], { stdio: 'ignore' });
  pairs.push(png, path.join(WEB, f.replace(/\.html$/, '.webp')));
  console.log('rendered', f);
}
// One Python run converts every page.
if (pairs.length) {
  execFileSync('python', ['-c', `import sys
from PIL import Image
a = sys.argv[1:]
for src, dst in zip(a[::2], a[1::2]):
    im = Image.open(src).convert('RGB')
    im.resize((${WEB_WIDTH}, round(im.height * ${WEB_WIDTH} / im.width)), Image.LANCZOS).save(dst, 'WEBP', quality=86, method=6)`, ...pairs]);
}
