import * as React from 'react';

/**
 * 3D icon artwork used in place of emoji and icon glyphs.
 *
 * Every icon comes from SalahIcons 3D (CC BY 4.0), so the site uses one icon
 * set. See /public/icons/3d/ATTRIBUTION.md.
 *
 * The image is sized in `em` so it keeps the size of the text it replaces.
 * It is decorative by default (empty alt, aria-hidden). Give the surrounding
 * control an aria-label when the icon is the only content.
 */
export type Icon3DName =
  | 'mosque'
  | 'mushaf'
  | 'qiblah-compass'
  | 'tasbih'
  | 'crescent'
  | 'sunrise'
  | 'kaaba'
  | 'ask-a-scholar'
  | 'giving-salam'
  | 'prayer-streak'
  | 'quran-app'
  | 'geometric-star'
  | 'sutrah'
  | 'lesson-complete'
  | 'halal-groceries'
  | 'time-and-direction'
  | 'zakat-calculator'
  | 'prayer-notification';

interface Icon3DProps {
  name: Icon3DName;
  className?: string;
  style?: React.CSSProperties;
}

export function Icon3D({ name, className, style }: Icon3DProps) {
  const base = `/icons/3d/salah/${name}`;

  return (
    <img
      src={`${base}@2x.webp`}
      srcSet={`${base}@2x.webp 2x, ${base}@3x.webp 3x`}
      alt=""
      aria-hidden="true"
      draggable={false}
      className={className}
      style={{
        width: '1em',
        height: '1em',
        display: 'inline-block',
        verticalAlign: '-0.125em',
        objectFit: 'contain',
        ...style,
      }}
    />
  );
}

/**
 * Emoji that have a SalahIcons 3D replacement. Anything not listed here keeps
 * its text glyph. That covers control glyphs such as ⬇️, ✓ and ✕, and brand
 * marks such as 🍎 and 🤖, which SalahIcons does not include.
 */
const EMOJI_TO_ICON3D: Record<string, Icon3DName> = {
  '🕌': 'mosque',
  '📖': 'mushaf',
  '🧭': 'qiblah-compass',
  '📿': 'tasbih',
  '🌙': 'crescent',
  '☽': 'crescent',
  '🕋': 'kaaba',
  '🌅': 'sunrise',
  '🔥': 'prayer-streak',
  '📲': 'quran-app',
  '📱': 'quran-app',
  '⭐': 'geometric-star',
  '✨': 'geometric-star',
  '🏅': 'lesson-complete',
  '🏆': 'prayer-streak',
  '📧': 'giving-salam',
  '✉': 'giving-salam',
  '💬': 'ask-a-scholar',
  '🔒': 'sutrah',
  '🛡️': 'sutrah',
  '🛡': 'sutrah',
  '❓': 'ask-a-scholar',
  '🏪': 'halal-groceries',
  '🌐': 'time-and-direction',
  '⚖️': 'zakat-calculator',
  '⚖': 'zakat-calculator',
  '⚠️': 'prayer-notification',
  '⚠': 'prayer-notification',
};

/** Renders a 3D icon for a mapped emoji, or the original text otherwise. */
export function Emoji3D({
  value,
  className,
  style,
}: {
  value: string;
  className?: string;
  style?: React.CSSProperties;
}) {
  const name = EMOJI_TO_ICON3D[value];
  if (!name) {
    return (
      <span className={className} style={style}>
        {value}
      </span>
    );
  }
  return <Icon3D name={name} className={className} style={style} />;
}
