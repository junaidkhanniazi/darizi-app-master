// FAQ accordion shared by the home page and the feature pages (pair it with faqNode for the markup).
type Props = { title: string; items: readonly (readonly [string, string])[] };

export default function Faq({ title, items }: Props) {
  return (
    <div className="wrap faq-in">
      <h2 className="sec-title reveal">{title}</h2>
      <div className="faq-list">
        {items.map(([q, a], i) => (
          <details key={q} className="faq-item" open={i === 0}>
            <summary>{q}</summary>
            <p>{a}</p>
          </details>
        ))}
      </div>
    </div>
  );
}
