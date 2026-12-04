import { pageMeta } from '../../data/meta';
import LegalPage, { Contact } from '../../components/LegalPage';
import PlayBadge from '../../components/PlayBadge';
import { PAGES, MAKER, MAKER_URL, ADDRESS, DEFINITION } from '../../data/site';

export const metadata = pageMeta(PAGES.about);

export default function About() {
  return (
    <LegalPage page={PAGES.about} heading="About Assan Tailor" schemaType="AboutPage">
      <p className="legal-lead">{DEFINITION}</p>

      <h2>Why we built it</h2>
      <p>
        Most tailor shops still keep measurements in a diary, orders in a register and the hisaab in a separate copy.
        Pages get lost, sizes get mixed up and it is hard to see who still owes money. Assan Tailor puts all of it in
        one app on the phone the shop owner already carries, in English or Urdu.
      </p>

      <h2>Who it is for</h2>
      <p>Gents and ladies tailors, boutiques, dress designers and stitching units, from one-person shops to busy ones with hundreds of customers.</p>

      <h2>Who makes it</h2>
      <p>
        Assan Tailor is made by <a href={MAKER_URL}>{MAKER}</a>, a software company in {ADDRESS.city}, {ADDRESS.country}.
      </p>

      <h2>Contact</h2>
      <Contact />

      <div className="legal-cta"><PlayBadge /></div>
    </LegalPage>
  );
}
