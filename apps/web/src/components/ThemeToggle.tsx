'use client';

import * as React from 'react';
import { useTheme } from 'next-themes';
import { Icon3D } from '@/components/common/Icon3D';

export function ThemeToggle() {
  const { theme, setTheme } = useTheme();
  const [mounted, setMounted] = React.useState(false);

  // Use useLayoutEffect to set mounted before render
  React.useLayoutEffect(() => {
    // eslint-disable-next-line react-hooks/set-state-in-effect
    setMounted(true);
  }, []);

  if (!mounted) {
    return <div style={{ width: 40, height: 40 }} />; // placeholder
  }

  return (
    <button
      onClick={() => setTheme(theme === 'dark' ? 'light' : 'dark')}
      className="btn-outline"
      style={{ padding: '8px', borderRadius: '50%', border: 'none' }}
      aria-label="Toggle theme"
    >
      {theme === 'dark' ? (
        <Icon3D name="sunrise" style={{ width: 20, height: 20, verticalAlign: 'middle' }} />
      ) : (
        <Icon3D name="crescent" style={{ width: 20, height: 20, verticalAlign: 'middle' }} />
      )}
    </button>
  );
}
