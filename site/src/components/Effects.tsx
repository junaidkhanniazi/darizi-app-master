'use client';
// Page-wide progressive enhancement: sticky-nav shadow (via a sentinel, no scroll listener),
// scroll-reveal for `.reveal` elements, and the footer year. Renders nothing.
import { useEffect } from 'react';

export default function Effects() {
  useEffect(() => {
    const yr = document.getElementById('yr');
    if (yr) yr.textContent = String(new Date().getFullYear());

    const nav = document.getElementById('nav');
    const top = document.getElementById('top');
    const observers: IntersectionObserver[] = [];
    if (nav && top) {
      const io = new IntersectionObserver(([e]) => nav.classList.toggle('scrolled', !e.isIntersecting));
      io.observe(top);
      observers.push(io);
    }

    const items = document.querySelectorAll('.reveal');
    if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) {
      items.forEach((el) => el.classList.add('in'));
    } else {
      const io = new IntersectionObserver((entries) => {
        entries.forEach((e) => {
          if (e.isIntersecting) { e.target.classList.add('in'); io.unobserve(e.target); }
        });
      }, { threshold: 0.14, rootMargin: '0px 0px -8% 0px' });
      items.forEach((el) => io.observe(el));
      observers.push(io);
    }
    return () => observers.forEach((o) => o.disconnect());
  }, []);
  return null;
}
