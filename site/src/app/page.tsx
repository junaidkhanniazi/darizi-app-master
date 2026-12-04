import Phone, { Shot } from '../components/Phone';
import PlayBadge from '../components/PlayBadge';
import Tour from '../components/Tour';
import Plans from '../components/Plans';
import Faq from '../components/Faq';
import Cta from '../components/Cta';
import { APP_NAME, GARMENTS, FAQ, FREE_LIMIT, GLANCE, DEFINITION, PAGES } from '../data/site';
import { JsonLd, graph, pageNode, appNode, faqNode } from '../data/schema';
import { FEATURES } from '../data/features';

const schema = graph(pageNode(PAGES.home), appNode, faqNode(FAQ));

const STEPS = [
  { img: 'illustration2', title: 'Take the measurements', text: 'Pick the garment and type the sizes straight into the order.' },
  { img: 'illustration1', title: 'Track the stitching', text: 'Move each order from Pending to Ready. Urgent ones stay on top of your mind.' },
  { img: 'illustration3', title: 'Deliver and send the bill', text: 'Mark it completed and share the PDF invoice on WhatsApp.' },
];

export default function Home() {
  return (
    <>
      <JsonLd data={schema} />

      {/* Hero */}
      <section className="hero">
        <div className="wrap hero-in">
          <div className="hero-copy">
            <p className="urdu-eyebrow" lang="ur" dir="rtl">درزی کا ڈیجیٹل رجسٹر</p>
            <h1>Run your tailor shop from your phone</h1>
            <p className="lead">Customers, measurements, orders and bills in one app. In English or Urdu, free to start.</p>
            <div className="hero-cta">
              <PlayBadge />
              <a href="#screens" className="btn btn-ghost">See the app</a>
            </div>
          </div>
          <div className="hero-art" aria-hidden="false">
            <div className="stitch" aria-hidden="true" />
            <Phone name="mobile-measurements" alt="Measurement form in Assan Tailor for a shalwar kameez order" className="p-back" />
            <Phone name="mobile-dashboard" alt="Assan Tailor orders screen with pending, ready and completed orders" eager className="p-front" />
          </div>
        </div>
      </section>

      {/* Statement */}
      <section className="statement">
        <div className="wrap">
          <p className="reveal">
            <s>The measurement diary.</s> <s>The order register.</s> <s>The hisaab copy.</s>{' '}
            <span>All of it now lives in one app on your phone.</span>
          </p>
        </div>
      </section>

      {/* Features bento */}
      <section id="features" className="features">
        <div className="wrap">
          <h2 className="sec-title reveal">Made for how a tailor shop works</h2>
          <div className="bento">
            <article className="cell cell-orders reveal">
              <div className="cell-text">
                <i className="ix ix-shopping_bag cell-icon" aria-hidden="true" />
                <h3>Orders that never get lost</h3>
                <p>Every stitching order moves from Pending to Ready to Completed. Urgent orders and today&apos;s deliveries stand out.</p>
                <a className="more" href={PAGES.orders.path}>How orders work <i className="ix ix-arrow_right_3" aria-hidden="true" /></a>
              </div>
              <div className="cell-shot">
                <Shot name="mobile-dashboard" alt="Order list with urgent orders and amounts" />
              </div>
            </article>

            <article className="cell cell-measure reveal">
              <i className="ix ix-ruler cell-icon" aria-hidden="true" />
              <h3>Measurement fields for every garment</h3>
              <p>Pick the garment and the right fields open. No sizes missed, no diary to search.</p>
              <div className="garments">
                {Object.entries(GARMENTS).map(([group, items]) => (
                  <div key={group}>
                    <span className="g-head">{group}</span>
                    <ul>{items.map((g) => <li key={g}>{g}</li>)}</ul>
                  </div>
                ))}
              </div>
              <a className="more" href={PAGES.measurements.path}>See every measurement field <i className="ix ix-arrow_right_3" aria-hidden="true" /></a>
            </article>

            <article className="cell cell-bill reveal">
              <i className="ix ix-receipt_text cell-icon" aria-hidden="true" />
              <h3>PDF bills on WhatsApp</h3>
              <p>One tap turns open orders into an invoice with your shop name, advance and balance.</p>
              <a className="more" href={PAGES.invoices.path}>About the bills <i className="ix ix-arrow_right_3" aria-hidden="true" /></a>
            </article>

            <article className="cell cell-urdu reveal">
              <p className="urdu-big" lang="ur" dir="rtl">اردو میں بھی چلائیں</p>
              <h3>English or Urdu</h3>
              <p>Switch the app to Urdu. Screens turn right to left, in proper Nastaliq, and bills come out in Urdu.</p>
              <a className="more" href={PAGES.urdu.path}>The app in Urdu <i className="ix ix-arrow_right_3" aria-hidden="true" /></a>
            </article>

            <article className="cell cell-money reveal">
              <i className="ix ix-chart cell-icon" aria-hidden="true" />
              <h3>Know your hisaab</h3>
              <p>Advance, balance and total for every order, plus monthly revenue and what is still to collect.</p>
            </article>
          </div>

          <div className="glance reveal" id="at-a-glance">
            <div className="glance-head">
              <h2>Assan Tailor at a glance</h2>
              <p>{DEFINITION}</p>
            </div>
            <dl>
              {GLANCE.map(([k, v]) => (
                <div key={k}><dt>{k}</dt><dd>{v}</dd></div>
              ))}
            </dl>
          </div>
        </div>
      </section>

      {/* Product tour */}
      <section id="screens" className="screens">
        <div className="wrap">
          <h2 className="sec-title reveal">See the app before you install it</h2>
          <Tour />
        </div>
      </section>

      {/* How it works */}
      <section className="how">
        <div className="wrap">
          <h2 className="sec-title reveal">From measuring tape to delivery</h2>
          <ol className="steps">
            {STEPS.map((s) => (
              <li key={s.title} className="step reveal">
                <img src={`/assets/${s.img}.webp`} width={800} height={533} alt="" loading="lazy" decoding="async" />
                <h3>{s.title}</h3>
                <p>{s.text}</p>
              </li>
            ))}
          </ol>
        </div>
      </section>

      {/* Pricing */}
      <section id="pricing" className="pricing">
        <div className="wrap pricing-in">
          <div className="pricing-copy reveal">
            <span className="kicker">Pricing</span>
            <h2>{FEATURES.pricing.h1}</h2>
            <p>Plans differ only by how many customers you can save. Start free and upgrade when your shop grows.</p>
            <div className="pricing-cta">
              <PlayBadge />
              <a className="btn btn-ghost" href={PAGES.pricing.path}>How payment works</a>
            </div>
          </div>
          <Plans className="reveal" />
        </div>
      </section>

      {/* FAQ */}
      <section id="faq" className="faq">
        <Faq title="Questions tailors ask" items={FAQ} />
      </section>

      {/* Final CTA */}
      <Cta heading={`Close the register. Open ${APP_NAME}.`} line={`Free for up to ${FREE_LIMIT} customers. Search for ${APP_NAME} on Google Play.`} />
    </>
  );
}
