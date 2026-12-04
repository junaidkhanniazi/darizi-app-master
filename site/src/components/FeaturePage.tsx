// Shell for /features/*/ and /pricing/: answer-first hero, optional page-specific sections (children),
// numbered steps, FAQ (with FAQPage markup), links to related pages and the Play CTA.
import Phone from './Phone';
import PlayBadge from './PlayBadge';
import Faq from './Faq';
import Cta from './Cta';
import { JsonLd, graph, pageNode, faqNode } from '../data/schema';
import { FEATURES, type FeatureKey } from '../data/features';
import { PAGES, APP_NAME, FREE_LIMIT, absUrl } from '../data/site';

type Props = { id: FeatureKey; art?: React.ReactNode; children?: React.ReactNode };

export default function FeaturePage({ id, art, children }: Props) {
  const page = PAGES[id];
  const f = FEATURES[id];
  const schema = graph(
    pageNode(page),
    {
      '@type': 'BreadcrumbList',
      itemListElement: [
        { '@type': 'ListItem', position: 1, name: APP_NAME, item: absUrl('/') },
        { '@type': 'ListItem', position: 2, name: f.kicker, item: absUrl(page.path) },
      ],
    },
    faqNode(f.faq),
  );

  return (
    <>
      <JsonLd data={schema} />

      <section className="fhero">
        <div className="wrap fhero-in">
          <div className="fhero-copy">
            <nav className="crumbs" aria-label="Breadcrumb"><a href="/">Home</a><span aria-hidden="true">/</span>{f.kicker}</nav>
            <h1>{f.h1}</h1>
            <p className="lead">{f.intro}</p>
            <PlayBadge />
          </div>
          <div className="fhero-art">
            {art ?? (f.shot && <Phone name={f.shot.name} alt={f.shot.alt} eager />)}
          </div>
        </div>
      </section>

      {children}

      <section className="fsteps">
        <div className="wrap">
          <h2 className="sec-title reveal">How it works</h2>
          <ol className="fsteps-list">
            {f.steps.map((s) => (
              <li key={s.title} className="reveal">
                <h3>{s.title}</h3>
                <p>{s.text}</p>
              </li>
            ))}
          </ol>
        </div>
      </section>

      <section className="faq">
        <Faq title="Common questions" items={f.faq} />
      </section>

      <section className="related">
        <div className="wrap">
          <h2 className="related-title">More in {APP_NAME}</h2>
          <ul className="related-list">
            {f.related.map((k) => (
              <li key={k}>
                <a href={PAGES[k].path}>
                  <span className="kicker">{FEATURES[k].kicker}</span>
                  <strong>{FEATURES[k].h1}</strong>
                  <i className="ix ix-arrow_right_3" aria-hidden="true" />
                </a>
              </li>
            ))}
          </ul>
        </div>
      </section>

      <Cta heading="Try it in your shop today" line={`Free for up to ${FREE_LIMIT} customers, on Android.`} />
    </>
  );
}
