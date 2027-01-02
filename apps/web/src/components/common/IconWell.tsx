import * as React from 'react';
import { Icon3D, type Icon3DName } from './Icon3D';

export type IconWellTint = 'sage' | 'sand' | 'mint' | 'ivory';
export type IconWellSize = 40 | 48 | 56 | 64 | 72;

/**
 * v2.1 icon container: sample-matched gradient, 1px border and soft glow
 * behind a SalahIcons 3D render (or arbitrary children).
 *
 * Tint → feature: sage = prayer/time, sand = Quran/recitation,
 * mint = dhikr/charity, ivory = qibla/utility.
 */
interface IconWellProps {
  /** SalahIcons 3D name; mutually exclusive with `children`. */
  icon?: Icon3DName;
  children?: React.ReactNode;
  tint?: IconWellTint;
  size?: IconWellSize;
  className?: string;
  style?: React.CSSProperties;
  /** When set, renders an accessible button with a 0.94 press scale. */
  onClick?: () => void;
  label?: string;
}

export function IconWell({
  icon,
  children,
  tint = 'sage',
  size = 56,
  className,
  style,
  onClick,
  label,
}: IconWellProps) {
  const inner = icon ? <Icon3D name={icon} /> : children;
  const classes = ['icon-well', className].filter(Boolean).join(' ');

  if (onClick) {
    return (
      <button
        type="button"
        aria-label={label}
        className={classes}
        data-tint={tint}
        data-size={size}
        onClick={onClick}
        style={style}
      >
        {inner}
      </button>
    );
  }

  return (
    <span
      className={classes}
      data-tint={tint}
      data-size={size}
      role={label ? 'img' : undefined}
      aria-label={label}
      style={style}
    >
      {inner}
    </span>
  );
}
