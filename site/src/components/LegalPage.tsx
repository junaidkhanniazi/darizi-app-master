// Shell for text pages (about, privacy, delete account): JSON-LD, the narrow column, the H1
// and an optional "Last updated" line. Metadata comes from pageMeta(PAGES.x) in each page file.
import { JsonLd, graph, pageNode } from '../data/schema';
import { EMAIL, MAKER, ADDRESS, PHONE, PHONE_INTL, UPDATED, type Page } from '../data/site';

type Props = { page: Page; heading: string; schemaType?: string; dated?: boolean; children: React.ReactNode };

export default function LegalPage({ page, heading, schemaType, dated = false, children }: Props) {
  return (
    <section className="legal">
      <JsonLd data={graph(pageNode(page, schemaType))} />
      <div className="wrap legal-in">
        <h1>{heading}</h1>
        {dated && <p className="legal-meta">Last updated {UPDATED}. For the Assan Tailor app on Google Play.</p>}
        {children}
      </div>
    </section>
  );
}

export function Contact() {
  return (
    <p>
      {MAKER}, {ADDRESS.street}, {ADDRESS.city}, {ADDRESS.country}<br />
      Email <a href={`mailto:${EMAIL}`}>{EMAIL}</a><br />
      Phone <a href={`tel:${PHONE_INTL}`}>{PHONE}</a>
    </p>
  );
}
