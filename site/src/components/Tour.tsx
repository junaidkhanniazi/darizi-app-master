'use client';
// Product tour: tabs + stacked panels (one grid cell, so the height never jumps and every image preloads).
// Autoplays every INTERVAL and pauses only while the section is off-screen or the tab is hidden.
// Deliberately not tied to prefers-reduced-motion or hover/focus: either stops it for good on many machines.
import { useEffect, useRef, useState } from 'react';
import Phone from './Phone';
import { TOUR } from '../data/site';

const INTERVAL = 2000;

export default function Tour() {
  const [active, setActive] = useState(0);
  const [running, setRunning] = useState(false);
  const root = useRef<HTMLDivElement>(null);
  const n = TOUR.length;

  const select = (i: number) => setActive(((i % n) + n) % n);

  useEffect(() => {
    const el = root.current;
    if (!el) return;
    let visible = false;
    const update = () => setRunning(visible && !document.hidden);
    const io = new IntersectionObserver(([e]) => { visible = e.isIntersecting; update(); }, { threshold: 0.35 });
    io.observe(el);
    document.addEventListener('visibilitychange', update);
    return () => { io.disconnect(); document.removeEventListener('visibilitychange', update); };
  }, []);

  useEffect(() => {
    if (!running) return;
    const t = setTimeout(() => setActive((a) => (a + 1) % n), INTERVAL);
    return () => clearTimeout(t);
  }, [running, active, n]);

  return (
    <div className={`tour${running ? '' : ' is-paused'}`} ref={root} style={{ '--tour-ms': `${INTERVAL}ms` } as React.CSSProperties}>
      <div className="tour-tabs" role="tablist" aria-label="App screens">
        {TOUR.map((s, i) => (
          <button
            key={s.id}
            type="button"
            role="tab"
            id={`tab-${s.id}`}
            aria-controls={`panel-${s.id}`}
            aria-selected={i === active}
            className="tour-tab"
            onClick={() => select(i)}
          >
            {s.tab}
          </button>
        ))}
      </div>

      <div className="tour-stack">
        {TOUR.map((s, i) => (
          <div
            key={s.id}
            id={`panel-${s.id}`}
            role="tabpanel"
            aria-labelledby={`tab-${s.id}`}
            className={`tour-panel${i === active ? '' : ' is-off'}`}
            inert={i !== active}
          >
            <Phone name={s.id} alt={s.alt} className="tour-phone" />
            <div className="tour-copy">
              <h3>{s.title}</h3>
              <p>{s.text}</p>
              <ul className="ticks">
                {s.points.map((p) => <li key={p}>{p}</li>)}
              </ul>
            </div>
          </div>
        ))}
      </div>

      <div className="tour-ctrl">
        <button type="button" className="tour-arrow" aria-label="Previous screen" onClick={() => select(active - 1)}>
          <i className="ix ix-arrow_right_3 flip" aria-hidden="true" />
        </button>
        <div className="tour-dots">
          {TOUR.map((s, i) => (
            <button
              key={i === active ? `${s.id}-on` : s.id}
              type="button"
              className="tour-dot"
              aria-label={`Show ${s.tab}`}
              aria-current={i === active}
              onClick={() => select(i)}
            >
              <i />
            </button>
          ))}
        </div>
        <button type="button" className="tour-arrow" aria-label="Next screen" onClick={() => select(active + 1)}>
          <i className="ix ix-arrow_right_3" aria-hidden="true" />
        </button>
      </div>
    </div>
  );
}
