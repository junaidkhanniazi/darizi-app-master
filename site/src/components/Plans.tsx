import { PLANS, rupees } from '../data/site';

// Plan list shared by the home pricing section and /pricing/.
export default function Plans({ className = '' }: { className?: string }) {
  return (
    <ul className={`plans ${className}`}>
      {PLANS.map((p) => (
        <li key={p.name} className={p.price === 0 ? 'plan is-free' : 'plan'}>
          <span className="plan-name">{p.name}</span>
          <span className="plan-cust">Up to {p.customers} customers</span>
          <span className="plan-price">{rupees(p.price)}<small>/month</small></span>
        </li>
      ))}
    </ul>
  );
}
