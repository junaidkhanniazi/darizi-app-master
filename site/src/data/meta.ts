import type { Metadata } from 'next';
import { APP_NAME, type Page } from './site';

// Next replaces (not merges) openGraph/twitter per page, so every page builds the full set here.
const OG_IMAGE = { url: '/assets/og.jpg', width: 1200, height: 630, alt: 'Assan Tailor, the tailor shop app: orders and measurements on a phone' };

export function pageMeta({ path, title, description }: Page): Metadata {
  return {
    title,
    description,
    alternates: { canonical: path },
    openGraph: { type: 'website', siteName: APP_NAME, locale: 'en_PK', url: path, title, description, images: [OG_IMAGE] },
    twitter: { card: 'summary_large_image', title, description, images: [OG_IMAGE.url] },
  };
}
