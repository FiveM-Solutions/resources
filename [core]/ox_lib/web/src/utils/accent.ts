import { Tuple } from '@mantine/core';

// Echo accent system. One hex drives everything: the bespoke Echo CSS vars (--accent*) and a
// generated 10-step Mantine ramp so themed controls follow the server's chosen colour too.
// Default is the house purple #a855f7 — servers override via `set ox:accentColor "#rrggbb"`.

export const DEFAULT_ACCENT = '#a855f7';

const clamp = (n: number) => Math.max(0, Math.min(255, Math.round(n)));

function hexToRgb(hex: string): [number, number, number] {
  let h = hex.replace('#', '').trim();
  if (h.length === 3) h = h[0] + h[0] + h[1] + h[1] + h[2] + h[2];
  const int = parseInt(h, 16);
  if (h.length !== 6 || Number.isNaN(int)) return [168, 85, 247]; // fall back to purple on bad input
  return [(int >> 16) & 255, (int >> 8) & 255, int & 255];
}

const rgbToHex = (r: number, g: number, b: number) =>
  '#' + [r, g, b].map((c) => clamp(c).toString(16).padStart(2, '0')).join('');

// mix a colour toward a target (white/black) by amt 0..1
function mix([r, g, b]: [number, number, number], t: [number, number, number], amt: number): [number, number, number] {
  return [r + (t[0] - r) * amt, g + (t[1] - g) * amt, b + (t[2] - b) * amt];
}

// perceived luminance 0..1 — decides black vs white text on an accent fill
function luminance([r, g, b]: [number, number, number]) {
  const f = (c: number) => {
    const s = c / 255;
    return s <= 0.03928 ? s / 12.92 : Math.pow((s + 0.055) / 1.055, 2.4);
  };
  return 0.2126 * f(r) + 0.7152 * f(g) + 0.0722 * f(b);
}

const WHITE: [number, number, number] = [255, 255, 255];
const BLACK: [number, number, number] = [0, 0, 0];

// 10-step ramp centred so index 5 == the accent (matches theme primaryShade 5)
export function buildAccentTuple(hex: string): Tuple<string, 10> {
  const base = hexToRgb(hex);
  const steps: Array<[number, number, number]> = [
    mix(base, WHITE, 0.86),
    mix(base, WHITE, 0.72),
    mix(base, WHITE, 0.48),
    mix(base, WHITE, 0.28),
    mix(base, WHITE, 0.12),
    base,
    mix(base, BLACK, 0.16),
    mix(base, BLACK, 0.3),
    mix(base, BLACK, 0.44),
    mix(base, BLACK, 0.58),
  ];
  return steps.map(([r, g, b]) => rgbToHex(r, g, b)) as unknown as Tuple<string, 10>;
}

// push the Echo CSS variables onto :root so the bespoke component CSS recolours live
export function applyAccentVars(hex: string) {
  const base = hexToRgb(hex);
  const lite = mix(base, WHITE, 0.24);
  const deep = mix(base, BLACK, 0.34);
  const text = luminance(base) > 0.6 ? '#0e0a1a' : '#ffffff';
  const root = document.documentElement.style;
  root.setProperty('--accent', rgbToHex(...base));
  root.setProperty('--accent-rgb', `${clamp(base[0])}, ${clamp(base[1])}, ${clamp(base[2])}`);
  root.setProperty('--accent-lite', rgbToHex(...lite));
  root.setProperty('--accent-deep', rgbToHex(...deep));
  root.setProperty('--accent-text', text);
}
