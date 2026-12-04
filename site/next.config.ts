import type { NextConfig } from 'next';

// Static export: `npm run build` writes plain HTML/CSS/JS to out/, ready for any static host (Hostinger).
const nextConfig: NextConfig = {
  output: 'export',
  trailingSlash: true, // /privacy/ → privacy/index.html, served by any static host without rewrites
  images: { unoptimized: true },
};

export default nextConfig;
