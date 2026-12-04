import type { MetadataRoute } from 'next';
import { APP_NAME, DESCRIPTION, BRAND_COLOR, BG_COLOR } from '../data/site';

export const dynamic = 'force-static';

export default function manifest(): MetadataRoute.Manifest {
  return {
    name: APP_NAME,
    short_name: APP_NAME,
    description: DESCRIPTION,
    start_url: '/',
    display: 'standalone',
    background_color: BG_COLOR,
    theme_color: BRAND_COLOR,
    icons: [
      { src: '/assets/icon.png', sizes: '192x192', type: 'image/png' },
      { src: '/assets/icon-512.png', sizes: '512x512', type: 'image/png' },
    ],
  };
}
