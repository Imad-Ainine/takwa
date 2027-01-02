'use client';

import * as React from 'react';

/**
 * v2.1 scroll reveal: fade + 24px rise over 480ms, staggered 60ms per index.
 * Collapses to fully visible under prefers-reduced-motion (see globals.css).
 */
interface RevealProps {
  children: React.ReactNode;
  index?: number;
  className?: string;
}

export function Reveal({ children, index = 0, className }: RevealProps) {
  const ref = React.useRef<HTMLDivElement>(null);
  const [visible, setVisible] = React.useState(false);

  React.useEffect(() => {
    const node = ref.current;
    if (!node) return;

    // Under prefers-reduced-motion, globals.css forces .reveal fully visible
    // without the class — no state update needed.
    if (
      typeof window === 'undefined' ||
      window.matchMedia('(prefers-reduced-motion: reduce)').matches
    ) {
      return;
    }

    if (typeof IntersectionObserver === 'undefined') {
      const frame = window.requestAnimationFrame(() => setVisible(true));
      return () => window.cancelAnimationFrame(frame);
    }

    const observer = new IntersectionObserver(
      (entries) => {
        for (const entry of entries) {
          if (entry.isIntersecting) {
            setVisible(true);
            observer.disconnect();
          }
        }
      },
      { threshold: 0.05, rootMargin: '0px 0px -8px 0px' },
    );
    observer.observe(node);
    return () => observer.disconnect();
  }, []);

  return (
    <div
      ref={ref}
      className={['reveal', visible ? 'is-visible' : '', className]
        .filter(Boolean)
        .join(' ')}
      style={{ '--reveal-delay': `${index * 60}ms` } as React.CSSProperties}
    >
      {children}
    </div>
  );
}
