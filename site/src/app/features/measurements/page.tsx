import FeaturePage from '../../../components/FeaturePage';
import { pageMeta } from '../../../data/meta';
import { PAGES, MEASUREMENTS } from '../../../data/site';

export const metadata = pageMeta(PAGES.measurements);

// The full field list per garment, straight from the app: the page's main reference content.
export default function Page() {
  return (
    <FeaturePage id="measurements">
      <section className="fields">
        <div className="wrap">
          <h2 className="sec-title reveal">Every garment and its fields</h2>
          <p className="fields-note reveal">All sizes are in inches. These are the exact fields the app shows for each garment.</p>
          {Object.entries(MEASUREMENTS).map(([group, garments]) => (
            <div key={group} className="fields-group">
              <h3>{group}</h3>
              <div className="fields-grid">
                {Object.entries(garments).map(([name, fields]) => (
                  <article key={name} className="garment reveal">
                    <h4>{name} <small>{fields.length} fields</small></h4>
                    <ul>{fields.map((x) => <li key={x}>{x}</li>)}</ul>
                  </article>
                ))}
              </div>
            </div>
          ))}
        </div>
      </section>
    </FeaturePage>
  );
}
