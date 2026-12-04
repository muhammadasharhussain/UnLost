// lib/core/theme/app_colors.dart
import 'package:flutter/material.dart';

/// Represents a foreground/background token pair and its required WCAG 2.1
/// minimum contrast ratio (4.5 for normal text, 3.0 for large text / UI icons /
/// borders / progress segments).
class ColorTokenPair {
  final String name;
  final Color foreground;
  final Color background;
  final double minRatio;

  const ColorTokenPair({
    required this.name,
    required this.foreground,
    required this.background,
    this.minRatio = 4.5,
  });
}

/// Design tokens for UnLost: Navy + Cream + Hot Pink (Contrast Accent).
///
/// Light Mode (Default):
///   - Page bg: cream #F6EFE0
///   - Section / Card surface: cream-surface #FFFBF2 (24px rounded)
///   - Row surface: cream-row #EFE6D2 (16px rounded)
///   - Border: warm taupe #8A7F68 (>= 3:1 against cream surfaces)
///   - Navy (primary): #0B1B3F
///   - Navy-deep: #07122B
///   - Navy-raised: #162B5E
///   - Hot pink (accent): #FF3D8B
///   - Pink ink (on cream): #A80052 (>= 4.5:1 on cream & pink-tinted chip fill)
///
/// Dark Mode:
///   - Page bg: navy-deep #07122B
///   - Section surface: navy #0B1B3F
///   - Row surface: navy-raised #162B5E
///   - Secondary interactive fill: navy-elevated #233B75
///   - Border: slate-navy #6B84BA (>= 3:1 against navy & navy-raised)
///   - Text: cream #F6EFE0
///   - Pink on dark: #FF6BA8 (>= 4.5:1 on navy-raised & dark pink chip fill)
class AppColors {
  // ── Core Navy & Cream Tokens ───────────────────────────────────────────────
  static const Color navy = Color(0xFF0B1B3F);
  static const Color navyDeep = Color(0xFF07122B);
  static const Color navyRaised = Color(0xFF162B5E);
  static const Color navyElevated = Color(0xFF233B75);

  static const Color cream = Color(0xFFF6EFE0);
  static const Color creamSurface = Color(0xFFFFFBF2);
  static const Color creamRow = Color(0xFFEFE6D2);
  static const Color creamBorder = Color(0xFF8A7F68); // >= 3.2:1 on creamRow / creamSurface

  // ── Hot Pink Accent ────────────────────────────────────────────────────────
  static const Color hotPink = Color(0xFFFF3D8B);
  static const Color pinkInk = Color(0xFFA80052); // >= 5.7:1 on creamRow & pinkChipBgLight
  static const Color pinkOnDark = Color(0xFFFF6BA8); // >= 5.0:1 on navyRaised & pinkChipBgDark
  static const Color onPink = Color(0xFF07122B); // >= 5.5:1 on hotPink
  static const Color pinkChipBgLight = Color(0xFFFCE0EC);
  static const Color pinkChipBgDark = Color(0xFF3B1D47);

  // ── Text & Typography (all solid opaque for guaranteed >= 4.5:1) ───────────
  static const Color ink = navy;
  static const Color textCream = cream;
  static const Color muted = Color(0xFF3E4B69); // >= 7.0:1 on creamRow / creamSurface
  static const Color mutedLight = Color(0xFFD0C9BC); // >= 8.3:1 on navyRaised / navy

  // ── Semantic Cards ─────────────────────────────────────────────────────────
  static const Color foundCardBg = creamSurface;
  static const Color foundCardBorder = navy;
  static const Color foundCardText = navy;

  static const Color lostCardBg = navy;
  static const Color lostCardText = cream;

  // ── Status Tokens (semantic chips & danger buttons, all >= 4.5:1) ──────────
  static const Color success = Color(0xFF047857);
  static const Color successInkLight = Color(0xFF065F46);
  static const Color successInkDark = Color(0xFF6EE7B7);
  static const Color successBgLight = Color(0xFFD1FAE5);
  static const Color successBgDark = Color(0xFF0D3834);
  static const Color successBg = successBgLight;

  static const Color warning = Color(0xFFB45309);
  static const Color warningInkLight = Color(0xFF92400E);
  static const Color warningInkDark = Color(0xFFFCD34D);
  static const Color warningBgLight = Color(0xFFFEF3C7);
  static const Color warningBgDark = Color(0xFF3D2A10);
  static const Color warningBg = warningBgLight;

  static const Color error = Color(0xFFB91C1C); // creamSurface on #B91C1C = 5.9:1
  static const Color errorInkLight = Color(0xFF991B1B);
  static const Color errorInkDark = Color(0xFFFCA5A5);
  static const Color errorBgLight = Color(0xFFFEE2E2);
  static const Color errorBgDark = Color(0xFF451A26);
  static const Color errorBg = errorBgLight;

  static const Color info = Color(0xFF1D4ED8);
  static const Color infoInkLight = Color(0xFF1E40AF);
  static const Color infoInkDark = Color(0xFF93C5FD);
  static const Color infoBgLight = Color(0xFFDBEAFE);
  static const Color infoBgDark = Color(0xFF172B57);
  static const Color infoBg = infoBgLight;

  // ── Disabled States (>= 4.5:1 text contrast) ───────────────────────────────
  static const Color disabledBgLight = Color(0xFFDCD3BE);
  static const Color disabledFgLight = Color(0xFF3E4B69);
  static const Color disabledBgDark = Color(0xFF1D305E);
  static const Color disabledFgDark = Color(0xFFB5B0A8);

  // ── Hover / Pressed / Focus States ─────────────────────────────────────────
  static const Color focusRingLight = pinkInk;
  static const Color focusRingDark = hotPink;
  static const Color hoverLight = Color(0xFFE6DCC4);
  static const Color pressedLight = Color(0xFFDCD0B4);
  static const Color hoverDark = Color(0xFF1E356E);
  static const Color pressedDark = Color(0xFF284385);

  // ── Aliases & Backward-Compatible Mappings ──────────────────────────────────
  static const Color black = navy;
  static const Color white = creamSurface;
  static const Color greyBg = cream;
  static const Color rowBg = creamRow;
  static const Color border = creamBorder;

  static const Color darkBg = navyDeep;
  static const Color darkSurface = navy;
  static const Color darkRow = navyRaised;
  static const Color darkBorder = Color(0xFF6B84BA); // >= 3.6:1 on navyRaised / navy

  static const Color darkTextPrimary = cream;
  static const Color darkTextSecondary = mutedLight;
  static const Color darkTextTertiary = Color(0xFFB5B0A8); // >= 6.2:1 on navyRaised

  static const Color lime = hotPink;
  static const Color softLime = pinkChipBgLight;
  static const Color onLime = navyDeep;

  static const Color mint = hotPink;
  static const Color mintInk = pinkInk;
  static const Color onMint = navyDeep;

  static const Color lavender = navy;
  static const Color lavenderSoft = creamRow;

  static const Color indigo = navy;
  static const Color indigoDeep = navyDeep;
  static const Color indigoRaised = navyRaised;

  static const Color primary = navy;
  static const Color primaryLight = navyRaised;
  static const Color primaryDark = navyDeep;
  static const Color primaryGlow = Color(0x33FF3D8B);

  static const Color accent = hotPink;
  static const Color accentDeep = pinkInk;
  static const Color onAccent = onPink;

  static const Color errorInk = errorInkLight;

  static const Color lightBg = cream;
  static const Color lightPanel = creamSurface;
  static const Color lightPanelBorder = creamBorder;
  static const Color lightCard = creamSurface;
  static const Color lightCardHover = hoverLight;
  static const Color lightCardSubtle = creamRow;
  static const Color lightSurface = creamSurface;
  static const Color lightBorder = creamBorder;
  static const Color lightTextPrimary = navy;
  static const Color lightTextSecondary = muted;
  static const Color lightTextTertiary = Color(0xFF4F5B75); // >= 5.5:1 on creamRow

  static const Color darkPanel = navy;
  static const Color darkCard = navy;
  static const Color darkPanelBorder = darkBorder;
  static const Color darkCardHover = hoverDark;
  static const Color darkCardSubtle = navyRaised;

  static const Color onRose = creamSurface;
  static const Color onCerulean = creamSurface;

  static const List<Color> vibrantPalette = [
    hotPink,
    navy,
    info,
    success,
    warning,
  ];

  static Color readable(Color c, Brightness b) {
    if (b == Brightness.dark) {
      if (c == hotPink || c == pinkInk) return pinkOnDark;
      if (c == success || c == successInkLight) return successInkDark;
      if (c == warning || c == warningInkLight) return warningInkDark;
      if (c == error || c == errorInkLight) return errorInkDark;
      if (c == info || c == infoInkLight) return infoInkDark;
      return c;
    }
    if (c == hotPink || c == pinkOnDark) return pinkInk;
    if (c == success || c == successInkDark) return successInkLight;
    if (c == warning || c == warningInkDark) return warningInkLight;
    if (c == error || c == errorInkDark) return errorInkLight;
    if (c == info || c == infoInkDark) return infoInkLight;
    return Color.lerp(c, navy, 0.45)!;
  }

  static Color chipBg(Color semanticBase, Brightness b) {
    final dark = b == Brightness.dark;
    if (semanticBase == hotPink || semanticBase == pinkInk || semanticBase == pinkOnDark) {
      return dark ? pinkChipBgDark : pinkChipBgLight;
    }
    if (semanticBase == success || semanticBase == successInkLight || semanticBase == successInkDark) {
      return dark ? successBgDark : successBgLight;
    }
    if (semanticBase == warning || semanticBase == warningInkLight || semanticBase == warningInkDark) {
      return dark ? warningBgDark : warningBgLight;
    }
    if (semanticBase == error || semanticBase == errorInkLight || semanticBase == errorInkDark) {
      return dark ? errorBgDark : errorBgLight;
    }
    if (semanticBase == info || semanticBase == infoInkLight || semanticBase == infoInkDark) {
      return dark ? infoBgDark : infoBgLight;
    }
    return dark ? navyRaised : creamRow;
  }

  // ── COMPLETE TOKEN PAIR AUDIT TABLE (LIGHT MODE) ───────────────────────────
  static const List<ColorTokenPair> lightTokenPairs = [
    // Body & muted text on page / section / row / card
    ColorTokenPair(name: 'light: body on page', foreground: navy, background: cream),
    ColorTokenPair(name: 'light: body on section', foreground: navy, background: creamSurface),
    ColorTokenPair(name: 'light: body on row', foreground: navy, background: creamRow),
    ColorTokenPair(name: 'light: muted on page', foreground: muted, background: cream),
    ColorTokenPair(name: 'light: muted on section', foreground: muted, background: creamSurface),
    ColorTokenPair(name: 'light: muted on row', foreground: muted, background: creamRow),
    ColorTokenPair(name: 'light: tertiary on row', foreground: lightTextTertiary, background: creamRow),
    // Navy Lost cards & Cream Found cards
    ColorTokenPair(name: 'light: text on navy card', foreground: cream, background: navy),
    ColorTokenPair(name: 'light: muted on navy card', foreground: mutedLight, background: navy),
    ColorTokenPair(name: 'light: text on cream card', foreground: navy, background: creamSurface),
    // Pink accent & semantic chips
    ColorTokenPair(name: 'light: text on hotPink', foreground: onPink, background: hotPink),
    ColorTokenPair(name: 'light: pink chip text on pink tint', foreground: pinkInk, background: pinkChipBgLight),
    ColorTokenPair(name: 'light: success chip', foreground: successInkLight, background: successBgLight),
    ColorTokenPair(name: 'light: warning chip', foreground: warningInkLight, background: warningBgLight),
    ColorTokenPair(name: 'light: error chip', foreground: errorInkLight, background: errorBgLight),
    ColorTokenPair(name: 'light: info chip', foreground: infoInkLight, background: infoBgLight),
    // Buttons (primary, secondary, pink, danger, outlined, disabled)
    ColorTokenPair(name: 'light: primary button', foreground: cream, background: navy),
    ColorTokenPair(name: 'light: secondary button', foreground: navy, background: creamRow),
    ColorTokenPair(name: 'light: pink button', foreground: onPink, background: hotPink),
    ColorTokenPair(name: 'light: danger Reject button', foreground: creamSurface, background: error),
    ColorTokenPair(name: 'light: outlined button', foreground: navy, background: creamSurface),
    ColorTokenPair(name: 'light: disabled button', foreground: disabledFgLight, background: disabledBgLight),
    // Inputs & search bar
    ColorTokenPair(name: 'light: input text', foreground: navy, background: creamRow),
    ColorTokenPair(name: 'light: input hint', foreground: muted, background: creamRow),
    ColorTokenPair(name: 'light: input error', foreground: errorInkLight, background: creamSurface),
    ColorTokenPair(name: 'light: search bar text', foreground: navy, background: creamSurface),
    ColorTokenPair(name: 'light: search bar hint', foreground: muted, background: creamSurface),
    // Bottom bar (navy pill)
    ColorTokenPair(name: 'light: bottom bar active', foreground: creamSurface, background: navy),
    ColorTokenPair(name: 'light: bottom bar inactive', foreground: darkTextTertiary, background: navy),
    // Tour tooltip, snackbar, dialog, date picker
    ColorTokenPair(name: 'light: tour tooltip', foreground: navy, background: creamSurface),
    ColorTokenPair(name: 'light: snackbar', foreground: creamSurface, background: navy),
    ColorTokenPair(name: 'light: tooltip', foreground: creamSurface, background: navy),
    ColorTokenPair(name: 'light: dialog', foreground: navy, background: creamSurface),
    ColorTokenPair(name: 'light: date picker header', foreground: cream, background: navy),
    // Progress segments against section & navy card (>= 3:1)
    ColorTokenPair(name: 'light: progress done on cream', foreground: pinkInk, background: creamSurface, minRatio: 3.0),
    ColorTokenPair(name: 'light: progress current on cream', foreground: navy, background: creamSurface, minRatio: 3.0),
    ColorTokenPair(name: 'light: progress pending on cream', foreground: creamBorder, background: creamSurface, minRatio: 3.0),
    ColorTokenPair(name: 'light: progress done on navy', foreground: hotPink, background: navy, minRatio: 3.0),
    ColorTokenPair(name: 'light: progress current on navy', foreground: cream, background: navy, minRatio: 3.0),
    ColorTokenPair(name: 'light: progress pending on navy', foreground: darkBorder, background: navy, minRatio: 3.0),
    // Borders & focus rings (>= 3:1)
    ColorTokenPair(name: 'light: border on section', foreground: creamBorder, background: creamSurface, minRatio: 3.0),
    ColorTokenPair(name: 'light: border on row', foreground: creamBorder, background: creamRow, minRatio: 3.0),
    ColorTokenPair(name: 'light: focus ring on section', foreground: focusRingLight, background: creamSurface, minRatio: 3.0),
    // Hover / pressed / selected
    ColorTokenPair(name: 'light: text on hover', foreground: navy, background: hoverLight),
    ColorTokenPair(name: 'light: text on pressed', foreground: navy, background: pressedLight),
  ];

  // ── COMPLETE TOKEN PAIR AUDIT TABLE (DARK MODE) ────────────────────────────
  static const List<ColorTokenPair> darkTokenPairs = [
    // Body & muted text on page / section / row / card
    ColorTokenPair(name: 'dark: body on page', foreground: cream, background: navyDeep),
    ColorTokenPair(name: 'dark: body on section', foreground: cream, background: navy),
    ColorTokenPair(name: 'dark: body on row', foreground: cream, background: navyRaised),
    ColorTokenPair(name: 'dark: muted on page', foreground: mutedLight, background: navyDeep),
    ColorTokenPair(name: 'dark: muted on section', foreground: mutedLight, background: navy),
    ColorTokenPair(name: 'dark: muted on row', foreground: mutedLight, background: navyRaised),
    ColorTokenPair(name: 'dark: tertiary on row', foreground: darkTextTertiary, background: navyRaised),
    // Navy cards
    ColorTokenPair(name: 'dark: text on navy card', foreground: cream, background: navyRaised),
    ColorTokenPair(name: 'dark: muted on navy card', foreground: mutedLight, background: navyRaised),
    // Pink accent & semantic chips
    ColorTokenPair(name: 'dark: text on hotPink', foreground: onPink, background: hotPink),
    ColorTokenPair(name: 'dark: pink chip text on pink tint', foreground: pinkOnDark, background: pinkChipBgDark),
    ColorTokenPair(name: 'dark: success chip', foreground: successInkDark, background: successBgDark),
    ColorTokenPair(name: 'dark: warning chip', foreground: warningInkDark, background: warningBgDark),
    ColorTokenPair(name: 'dark: error chip', foreground: errorInkDark, background: errorBgDark),
    ColorTokenPair(name: 'dark: info chip', foreground: infoInkDark, background: infoBgDark),
    // Buttons (primary, secondary Chat, pink, danger Reject, outlined, disabled)
    ColorTokenPair(name: 'dark: primary button', foreground: navy, background: creamSurface),
    ColorTokenPair(name: 'dark: secondary Chat button', foreground: cream, background: navyElevated),
    ColorTokenPair(name: 'dark: secondary button border on section', foreground: darkBorder, background: navy, minRatio: 3.0),
    ColorTokenPair(name: 'dark: pink button', foreground: onPink, background: hotPink),
    ColorTokenPair(name: 'dark: danger Reject button', foreground: creamSurface, background: error),
    ColorTokenPair(name: 'dark: outlined button', foreground: cream, background: navy),
    ColorTokenPair(name: 'dark: disabled button', foreground: disabledFgDark, background: disabledBgDark),
    // Inputs & search bar
    ColorTokenPair(name: 'dark: input text', foreground: cream, background: navyRaised),
    ColorTokenPair(name: 'dark: input hint', foreground: mutedLight, background: navyRaised),
    ColorTokenPair(name: 'dark: input error', foreground: errorInkDark, background: navy),
    ColorTokenPair(name: 'dark: search bar text', foreground: cream, background: navy),
    ColorTokenPair(name: 'dark: search bar hint', foreground: mutedLight, background: navy),
    // Bottom bar (navyRaised pill)
    ColorTokenPair(name: 'dark: bottom bar active', foreground: cream, background: navyRaised),
    ColorTokenPair(name: 'dark: bottom bar inactive', foreground: darkTextTertiary, background: navyRaised),
    // Tour tooltip, snackbar, dialog, date picker
    ColorTokenPair(name: 'dark: tour tooltip', foreground: cream, background: navy),
    ColorTokenPair(name: 'dark: snackbar', foreground: navy, background: creamSurface),
    ColorTokenPair(name: 'dark: tooltip', foreground: navy, background: creamSurface),
    ColorTokenPair(name: 'dark: dialog', foreground: cream, background: navy),
    ColorTokenPair(name: 'dark: date picker header', foreground: navy, background: creamSurface),
    // Progress segments against section & card (>= 3:1)
    ColorTokenPair(name: 'dark: progress done on navy', foreground: hotPink, background: navy, minRatio: 3.0),
    ColorTokenPair(name: 'dark: progress current on navy', foreground: cream, background: navy, minRatio: 3.0),
    ColorTokenPair(name: 'dark: progress pending on navy', foreground: darkBorder, background: navy, minRatio: 3.0),
    ColorTokenPair(name: 'dark: progress done on navyRaised', foreground: pinkOnDark, background: navyRaised, minRatio: 3.0),
    ColorTokenPair(name: 'dark: progress pending on navyRaised', foreground: darkBorder, background: navyRaised, minRatio: 3.0),
    // Borders & focus rings (>= 3:1)
    ColorTokenPair(name: 'dark: border on section', foreground: darkBorder, background: navy, minRatio: 3.0),
    ColorTokenPair(name: 'dark: border on row', foreground: darkBorder, background: navyRaised, minRatio: 3.0),
    ColorTokenPair(name: 'dark: focus ring on section', foreground: focusRingDark, background: navy, minRatio: 3.0),
    // Hover / pressed / selected
    ColorTokenPair(name: 'dark: text on hover', foreground: cream, background: hoverDark),
    ColorTokenPair(name: 'dark: text on pressed', foreground: cream, background: pressedDark),
  ];
}
