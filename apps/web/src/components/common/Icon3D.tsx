import * as React from 'react';

/**
 * 3D icon artwork used in place of emoji and icon glyphs.
 *
 * Religious subjects come from SalahIcons 3D (CC BY 4.0), general subjects
 * from TamCon 3D Icons (CC BY 4.0). See /public/icons/3d/ATTRIBUTION.md.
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
  | 'apple'
  | 'envelope'
  | 'chat'
  | 'flame'
  | 'smartphone'
  | 'star'
  | 'crown'
  | 'lock'
  | 'moon'
  | 'sun'
  | 'ask-a-scholar'
  | 'robot'
  | 'convenience-store'
  | 'globe'
  | 'shield'
  | 'balance-scale'
  | 'warning';

/** Fluent Emoji 3D files (MIT), named by code point. See /public/icons/3d/fluent/ATTRIBUTION.md. */
const FLUENT_FILES: Partial<Record<Icon3DName, string>> = {
  robot: '1f916',
  'convenience-store': '1f3ea',
  globe: '1f310',
  shield: '1f6e1-fe0f',
  'balance-scale': '2696-fe0f',
  warning: '26a0-fe0f',
};

const SALAH_ICONS = new Set<Icon3DName>([
  'mosque',
  'mushaf',
  'qiblah-compass',
  'tasbih',
  'crescent',
  'sunrise',
  'kaaba',
  'ask-a-scholar',
]);

interface Icon3DProps {
  name: Icon3DName;
  className?: string;
  style?: React.CSSProperties;
}

export function Icon3D({ name, className, style }: Icon3DProps) {
  const fluentFile = FLUENT_FILES[name];
  const isSalah = SALAH_ICONS.has(name);
  const base = fluentFile
    ? `/icons/3d/fluent/${fluentFile}`
    : isSalah
      ? `/icons/3d/salah/${name}`
      : `/icons/3d/tamcon/clay/${name}`;
  const src = isSalah ? `${base}@2x.webp` : `${base}.webp`;
  const srcSet = isSalah ? `${base}@2x.webp 2x, ${base}@3x.webp 3x` : undefined;

  return (
    <img
      src={src}
      srcSet={srcSet}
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
 * Emoji that have a 3D replacement. Anything not listed here keeps its text
 * glyph. Control glyphs such as ⬇️, ✓ and ✕ are not content icons, so they are
 * not mapped.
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
  '🔥': 'flame',
  '📲': 'smartphone',
  '🍎': 'apple',
  '⭐': 'star',
  '✨': 'star',
  '🏅': 'crown',
  '🏆': 'crown',
  '📧': 'envelope',
  '💬': 'chat',
  '🔒': 'lock',
  '❓': 'ask-a-scholar',
  '🤖': 'robot',
  '🏪': 'convenience-store',
  '🌐': 'globe',
  '🛡️': 'shield',
  '🛡': 'shield',
  '⚖️': 'balance-scale',
  '⚖': 'balance-scale',
  '⚠️': 'warning',
  '⚠': 'warning',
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
