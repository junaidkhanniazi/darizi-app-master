import PlayBadge from './PlayBadge';

// Closing call to action at the bottom of the home and feature pages.
export default function Cta({ heading, line }: { heading: string; line: string }) {
  return (
    <section className="cta">
      <div className="wrap cta-in reveal">
        <h2>{heading}</h2>
        <p>{line}</p>
        <PlayBadge />
      </div>
    </section>
  );
}
