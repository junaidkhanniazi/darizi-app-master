import PlayBadge from '../components/PlayBadge';

export const metadata = { title: 'Page not found | Assan Tailor', robots: { index: false }, alternates: { canonical: null } };

export default function NotFound() {
  return (
    <section className="legal">
      <div className="wrap legal-in">
        <h1>This page does not exist</h1>
        <p>The link may be old or mistyped. Start again from the <a href="/">Assan Tailor home page</a>, or get the app below.</p>
        <div className="legal-cta"><PlayBadge /></div>
      </div>
    </section>
  );
}
