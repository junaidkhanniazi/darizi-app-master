import type { Metadata, Viewport } from 'next';
import localFont from 'next/font/local';
import Effects from '../components/Effects';
import PlayBadge from '../components/PlayBadge';
import { BASE, PLAY, EMAIL, MAKER, MAKER_URL, NAV, PAGES, BRAND_COLOR } from '../data/site';
import { pageMeta } from '../data/meta';
import { FEATURES, FEATURE_PAGES } from '../data/features';
import './globals.css';

const outfit = localFont({
  src: './fonts/Outfit-var.woff2',
  weight: '400 800',
  display: 'swap',
  variable: '--font-sans',
});
// Subset of the app's bundled Noto Nastaliq Urdu: only the glyphs the page's Urdu lines use.
const nastaliq = localFont({
  src: './fonts/Nastaliq-sub.woff2',
  display: 'swap',
  preload: false,
  variable: '--font-urdu',
});

export const metadata: Metadata = {
  metadataBase: new URL(BASE),
  ...pageMeta(PAGES.home),
  icons: { icon: [{ url: '/favicon.ico', sizes: 'any' }, { url: '/assets/icon.png', type: 'image/png' }], apple: '/assets/icon.png' },
};

export const viewport: Viewport = {
  themeColor: BRAND_COLOR,
  colorScheme: 'light dark',
};

function Mark() {
  return <a href="/" className="mark"><img src="/assets/icon-64.png" width={32} height={32} alt="" />Assan Tailor</a>;
}

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en" className={`${outfit.variable} ${nastaliq.variable}`}>
      <body>
        <div id="top" aria-hidden="true" />
        <header className="nav" id="nav">
          <div className="wrap nav-in">
            <Mark />
            <nav className="nav-links" aria-label="Main">
              {NAV.map(([href, label]) => <a key={href} href={href}>{label}</a>)}
            </nav>
            <PlayBadge small />
          </div>
        </header>
        <main>{children}</main>
        <footer className="foot">
          <div className="wrap foot-in">
            <div className="foot-brand">
              <Mark />
              <p>Tailor shop app for Pakistan: customers, measurements, orders and bills in English or Urdu.</p>
            </div>
            <div className="foot-col">
              <h2>Product</h2>
              {NAV.map(([href, label]) => <a key={href} href={href}>{label}</a>)}
            </div>
            <div className="foot-col">
              <h2>Features</h2>
              {FEATURE_PAGES.map((k) => <a key={k} href={PAGES[k].path}>{FEATURES[k].kicker}</a>)}
            </div>
            <div className="foot-col">
              <h2>Contact</h2>
              <a href={`mailto:${EMAIL}`}>{EMAIL}</a>
              <a href={PLAY} target="_blank" rel="noopener">Google Play</a>
              <a href="/about/">About</a>
            </div>
            <div className="foot-col">
              <h2>Legal</h2>
              <a href="/privacy/">Privacy policy</a>
              <a href="/delete-account/">Delete account</a>
            </div>
          </div>
          <div className="wrap foot-bottom">
            <span>&copy; <span id="yr">2026</span> Assan Tailor</span>
            <span>Made by <a href={MAKER_URL}>{MAKER}</a></span>
          </div>
        </footer>
        <Effects />
      </body>
    </html>
  );
}
