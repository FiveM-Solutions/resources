import { MantineThemeOverride, Tuple } from '@mantine/core';

// Echo purple — index 5 is the brand #a855f7. Filled controls use primaryShade below.
const echo: Tuple<string, 10> = [
  '#f6edff', '#e7d6ff', '#cea9ff', '#b579fb', '#a557f8',
  '#a855f7', '#9333ea', '#7e22ce', '#6b21a8', '#581c87',
];

// dark[0..2] = TEXT (kept bright/white per house preference); dark[4..9] = violet-black SURFACES.
const dark: Tuple<string, 10> = [
  '#ffffff', '#f1eef9', '#ddd7ea', '#565073', '#3a3556',
  '#2a2440', '#1c1730', '#151022', '#0e0a1a', '#08070c',
];

export const theme: MantineThemeOverride = {
  colorScheme: 'dark',
  fontFamily: 'Inter, Roboto, sans-serif',
  fontFamilyMonospace: 'Inter, monospace',
  primaryColor: 'echo',
  primaryShade: 5,
  defaultRadius: 6, // Prism-tight corners, not stock-Mantine rounded
  shadows: { sm: '0 4px 14px rgba(0, 0, 0, 0.5)' },
  colors: { echo, dark },
  // Prism-feel tokens: hairline white framing over near-black glass surfaces (Echo-recolored).
  other: {
    surface: 'rgba(20, 16, 34, 0.86)',
    hairline: 'rgba(255, 255, 255, 0.10)',
    hairlineStrong: 'rgba(255, 255, 255, 0.16)',
  },
  components: {
    Button: {
      styles: { root: { border: 'none', fontWeight: 700 } },
    },
    // solid violet-black dialog surfaces with the Prism hairline frame (fixes see-through modals).
    Modal: {
      styles: (t) => ({
        modal: {
          backgroundColor: t.colors.dark[7],
          border: `1px solid ${t.other.hairline}`,
          // Echo signature: hairline top edge + purple LEFT accent edge, matching the lab dialogs
          boxShadow: `inset 0 1px 0 ${t.other.hairline}, inset 3px 0 0 ${t.fn.primaryColor()}, ${t.shadows.sm}`,
        },
        overlay: { backgroundColor: 'rgba(4, 3, 8, 0.6)' },
      }),
    },
    // popovers / hovercards / tooltips get the same framed glass
    HoverCard: {
      styles: (t) => ({ dropdown: { backgroundColor: t.colors.dark[7], border: `1px solid ${t.other.hairline}` } }),
    },
    Popover: {
      styles: (t) => ({ dropdown: { backgroundColor: t.colors.dark[7], border: `1px solid ${t.other.hairline}` } }),
    },
  },
};
