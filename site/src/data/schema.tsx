// JSON-LD nodes shared by every page. Facts come from site.ts only; no ratings or reviews
// until real Play Store ones exist.
import {
  BASE, absUrl, APP_NAME, type Page, PLAY, EMAIL, PHONE_INTL, ADDRESS, MAKER, MAKER_URL, MAKER_SAME_AS,
  DEFINITION, GLANCE, PLANS, UPDATED, TOUR,
} from './site';

const ORG_ID = MAKER_URL + '#org';
const SITE_ID = BASE + '#website';
const APP_ID = BASE + '#app';

const orgNode = {
  '@type': 'Organization',
  '@id': ORG_ID,
  name: MAKER,
  alternateName: 'GOFTECH',
  url: MAKER_URL,
  email: EMAIL,
  telephone: PHONE_INTL,
  address: {
    '@type': 'PostalAddress',
    streetAddress: ADDRESS.street,
    addressLocality: ADDRESS.city,
    addressCountry: ADDRESS.countryCode,
  },
  contactPoint: {
    '@type': 'ContactPoint',
    contactType: 'customer support',
    email: EMAIL,
    telephone: PHONE_INTL,
    areaServed: 'PK',
    availableLanguage: ['English', 'Urdu'],
  },
  sameAs: MAKER_SAME_AS,
};

const websiteNode = {
  '@type': 'WebSite',
  '@id': SITE_ID,
  url: BASE,
  name: APP_NAME,
  alternateName: ['Asaan Tailor'],
  publisher: { '@id': ORG_ID },
  inLanguage: 'en',
};

const prices = PLANS.map((p) => p.price);

export const appNode = {
  '@type': 'MobileApplication',
  '@id': APP_ID,
  name: APP_NAME,
  alternateName: ['Asaan Tailor', 'TailorBook'],
  description: DEFINITION,
  url: BASE,
  installUrl: PLAY,
  downloadUrl: PLAY,
  image: BASE + 'assets/icon.png',
  screenshot: TOUR.map((s) => BASE + `screenshots/${s.id}.webp`),
  operatingSystem: 'Android',
  applicationCategory: 'BusinessApplication',
  applicationSubCategory: 'Tailor shop management',
  inLanguage: ['en', 'ur'],
  countriesSupported: 'PK',
  featureList: GLANCE.map(([k, v]) => `${k}: ${v}`),
  publisher: { '@id': ORG_ID },
  author: { '@id': ORG_ID },
  offers: {
    '@type': 'AggregateOffer',
    priceCurrency: 'PKR',
    lowPrice: Math.min(...prices),
    highPrice: Math.max(...prices),
    offerCount: PLANS.length,
  },
};

// A WebPage node for any page; `about` ties it to the app entity.
export function pageNode({ path, title, description }: Page, type = 'WebPage') {
  return {
    '@type': type,
    '@id': absUrl(path) + '#webpage',
    url: absUrl(path),
    name: title,
    description,
    isPartOf: { '@id': SITE_ID },
    about: { '@id': APP_ID },
    publisher: { '@id': ORG_ID },
    inLanguage: 'en',
    dateModified: UPDATED,
  };
}

export function faqNode(items: readonly (readonly [string, string])[]) {
  return {
    '@type': 'FAQPage',
    mainEntity: items.map(([q, a]) => ({ '@type': 'Question', name: q, acceptedAnswer: { '@type': 'Answer', text: a } })),
  };
}

export function graph(...nodes: object[]) {
  return { '@context': 'https://schema.org', '@graph': [orgNode, websiteNode, ...nodes] };
}

export function JsonLd({ data }: { data: object }) {
  return <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(data) }} />;
}
