/**
 * Application-wide constants: colors, spacing, font sizes.
 */
export class Constants {
  // ── Color Palette ──
  static readonly COLOR_PRIMARY = '#1E88E5';
  static readonly COLOR_PRIMARY_LIGHT = '#E3F2FD';
  static readonly COLOR_ACCENT = '#FF6F00';
  static readonly COLOR_BACKGROUND = '#F5F5F5';
  static readonly COLOR_SURFACE = '#FFFFFF';
  static readonly COLOR_CARD = '#FFFFFF';
  static readonly COLOR_TEXT_PRIMARY = '#212121';
  static readonly COLOR_TEXT_SECONDARY = '#757575';
  static readonly COLOR_TEXT_HINT = '#BDBDBD';
  static readonly COLOR_DIVIDER = '#E0E0E0';
  static readonly COLOR_SUCCESS = '#4CAF50';
  static readonly COLOR_WARNING = '#FFC107';
  static readonly COLOR_ERROR = '#F44336';

  // ── Category Colors ──
  static readonly CATEGORY_COLORS: string[] = [
    '#1E88E5', '#43A047', '#E53935', '#8E24AA',
    '#FB8C00', '#00ACC1', '#3949AB', '#7CB342'
  ];

  // ── Spacing ──
  static readonly SPACE_XS = 4;
  static readonly SPACE_SM = 8;
  static readonly SPACE_MD = 12;
  static readonly SPACE_LG = 16;
  static readonly SPACE_XL = 20;
  static readonly SPACE_XXL = 24;

  // ── Border Radius ──
  static readonly RADIUS_SM = 8;
  static readonly RADIUS_MD = 12;
  static readonly RADIUS_LG = 16;
  static readonly RADIUS_XL = 24;
  static readonly RADIUS_FULL = 50;

  // ── Font Sizes ──
  static readonly FONT_XS = 10;
  static readonly FONT_SM = 12;
  static readonly FONT_MD = 14;
  static readonly FONT_LG = 16;
  static readonly FONT_XL = 18;
  static readonly FONT_XXL = 22;
  static readonly FONT_TITLE = 26;

  // ── Component Sizes ──
  static readonly TAB_BAR_HEIGHT = 56;
  static readonly TOOLBAR_HEIGHT = 48;
  static readonly SEARCH_BAR_HEIGHT = 44;
  static readonly CARD_MIN_HEIGHT = 100;
  static readonly FAB_SIZE = 56;
  static readonly CHIP_HEIGHT = 32;
}
