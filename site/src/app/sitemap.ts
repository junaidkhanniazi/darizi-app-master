import type { MetadataRoute } from 'next';
import { absUrl, PAGES, UPDATED } from '../data/site';

export const dynamic = 'force-static';

export default function sitemap(): MetadataRoute.Sitemap {
  return Object.values(PAGES).map((p) => ({
    url: absUrl(p.path),
    lastModified: UPDATED,
    priority: p.priority,
  }));
}
