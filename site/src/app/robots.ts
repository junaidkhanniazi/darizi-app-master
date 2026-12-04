import type { MetadataRoute } from 'next';
import { BASE } from '../data/site';

export const dynamic = 'force-static';

// Open to every crawler, including AI search and answer engines, so Assan Tailor can be found and cited.
export default function robots(): MetadataRoute.Robots {
  return {
    rules: { userAgent: '*', allow: '/' },
    sitemap: BASE + 'sitemap.xml',
  };
}
