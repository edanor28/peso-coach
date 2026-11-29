import { Platform } from 'react-native';

/**
 * Paleta oficial PesoCoach ("Obsidian Carmine & Champagne Platinum").
 * Modo oscuro exclusivo. Prohibido usar verde, índigo o azul frío.
 */
export const Palette = {
  ink: '#0A0A0C',
  bgBase: '#0A0A0C',
  matte: '#131418',
  surfaceMatte: '#131418',
  surfaceElevated: '#1B1D24',
  surfaceGlass: 'rgba(30, 32, 40, 0.72)',
  surfaceGlassStrong: 'rgba(26, 28, 36, 0.86)',

  borderSubtle: '#1C1E26',
  borderStrong: '#2D303D',
  glassBorder: 'rgba(255, 255, 255, 0.11)',
  glassHighlight: 'rgba(255, 255, 255, 0.06)',

  burgundy: '#9B111E',
  red: '#E63946',
  redHi: '#FF535B',
  redDeep: '#9B111E',
  redText: '#FF8576',
  blush: '#F2B3A9',
  redTint: 'rgba(230, 57, 70, 0.14)',
  redBorderTint: 'rgba(230, 57, 70, 0.36)',

  champagne: '#F3E5AB',
  gold: '#E5C07B',
  goldDark: '#564400',
  goldTint: 'rgba(229, 192, 123, 0.14)',
  goldBorderTint: 'rgba(229, 192, 123, 0.35)',

  paper: '#F7F7F8',
  textPrimary: '#F7F7F8',
  textSecondary: '#9E9EA7',
  textTertiary: '#62646F',
  muted: '#9E9EA7',

  overlayBackdrop: 'rgba(5, 5, 7, 0.78)',
} as const;

export const Spacing = {
  xs: 6,
  sm: 10,
  md: 16,
  lg: 20,
  xl: 24,
  xxl: 32,
} as const;

export const Radii = {
  sm: 10,
  md: 14,
  lg: 18,
  xl: 22,
  xxl: 26,
  pill: 999,
} as const;

export const Fonts = {
  serifRegular: Platform.select({
    web: '"Instrument Serif", Georgia, serif',
    default: 'InstrumentSerif-Regular',
  }) as string,
  serifItalic: Platform.select({
    web: '"Instrument Serif", Georgia, serif',
    default: 'InstrumentSerif-Italic',
  }) as string,
  sans: Platform.select({
    web: '-apple-system, BlinkMacSystemFont, "SF Pro Display", "Segoe UI", Roboto, sans-serif',
    ios: 'System',
    default: 'sans-serif',
  }) as string,
} as const;
