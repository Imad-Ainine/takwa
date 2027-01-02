'use client';

import React, { useEffect, useRef } from 'react';
import { useTranslations } from 'next-intl';
import { Emoji3D } from '@/components/common/Icon3D';
import { IconWell } from '@/components/common/IconWell';

// v2.1 IconWell tints sampled from the SalahIcons 3D renders. Surface colors
// come from CSS custom properties so dark and light themes switch together.
const FEATURE_ICONS = [
  { key: 'prayerTimes', icon: '🕌', tint: 'sage' },
  { key: 'quran', icon: '📖', tint: 'sand' },
  { key: 'qibla', icon: '🧭', tint: 'ivory' },
  { key: 'checklist', icon: '⚖️', tint: 'ivory' },
  { key: 'azkar', icon: '📿', tint: 'mint' },
  { key: 'asma', icon: '✨', tint: 'sand' },
  { key: 'ramadan', icon: '🌙', tint: 'sage' },
  { key: 'notifications', icon: '🛡️', tint: 'mint' },
] as const;

export default function FeaturesSection() {
  const t = useTranslations('HomePage');
  const sectionRef = useRef<HTMLElement>(null);

  useEffect(() => {
    const el = sectionRef.current;
    if (!el) return;
    const pref = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    if (pref) {
      el.classList.add('features-visible');
      return;
    }
    const observer = new IntersectionObserver(
      ([entry]) => {
        if (entry.isIntersecting) {
          el.classList.add('features-visible');
          observer.disconnect();
        }
      },
      { threshold: 0.08, rootMargin: '0px 0px -50px 0px' }
    );
    observer.observe(el);
    return () => observer.disconnect();
  }, []);

  return (
    <section ref={sectionRef} className="section features-section" id="features">
      <div className="container">
        {/* Section Header */}
        <div className="features-header">
          <div className="trust-badge" style={{ marginBottom: '20px' }}>
            <span className="dot" />
            {t('featuresTag')}
          </div>
          <h2 className="gold-text features-title">{t('featuresTitle')}</h2>
          <p className="features-subtitle">{t('featuresSubtitle')}</p>
        </div>

        {/* Features Grid */}
        <div className="features-grid">
          {FEATURE_ICONS.map(({ key, icon, tint }, i) => (
            <div
              key={key}
              className="mihrab-card feature-card"
              style={
                {
                  '--feature-color': `var(--glow-${tint})`,
                  '--feature-border': `var(--well-border-${tint})`,
                  '--card-delay': `${i * 0.06}s`,
                } as React.CSSProperties
              }
            >
              <div className="feature-icon-wrap">
                <IconWell tint={tint} size={56}>
                  <span className="feature-icon" aria-hidden="true"><Emoji3D value={icon} /></span>
                </IconWell>
              </div>
              <h3 className="feature-title">{t(`features.${key}.title`)}</h3>
              <p className="feature-desc">{t(`features.${key}.description`)}</p>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
}
