// lib/core/theme/app_colors.dart
import 'package:flutter/material.dart';

/// Design tokens for Unlost: Navy + Cream + Hot Pink (Contrast Accent).
///
/// Light Mode (Default):
///   - Page bg: cream #F6EFE0
///   - Section / Card surface: cream-surface #FFFBF2 (24px rounded)
///   - Row surface: cream-row #EFE6D2 (16px rounded)
///   - Border: cream-border #E3D8BD
///   - Navy (primary): #0B1B3F (bottom nav bar, primary buttons, Lost cards, headings, text)
///   - Navy-deep: #07122B
///   - Navy-raised: #162B5E
///   - Hot pink (accent): #FF3D8B (active nav dot, status pills, toggles, "You are here", unread dots, chip underline)
///   - Pink ink: #C4005F (for pink text on cream)
///   - Muted text: Navy at 65% opacity (#0B1B3F with alpha 0.65)
///
/// Semantic cards:
///   - Found card = cream-surface (#FFFBF2) with a navy outline (Border.all(color: navy, width: 1.5))
///   - Lost card = navy (#0B1B3F) with cream (#F6EFE0) text
///
/// Dark Mode (Optional toggle):
///   - Page bg: #07122B
///   - Section surface: #0B1B3F
///   - Row surface: #162B5E
///   - Text: cream #F6EFE0
///   - Same hot pink #FF3D8B
class AppColors {
  // ── Core Navy & Cream Tokens ───────────────────────────────────────────────
  static const Color navy = Color(0xFF0B1B3F);
  static const Color navyDeep = Color(0xFF07122B);
  static const Color navyRaised = Color(0xFF162B5E);

  static const Color cream = Color(0xFFF6EFE0);
  static const Color creamSurface = Color(0xFFFFFBF2);
  static const Color creamRow = Color(0xFFEFE6D2);
  static const Color creamBorder = Color(0xFFE3D8BD);

  // ── Hot Pink Accent ────────────────────────────────────────────────────────
  static const Color hotPink = Color(0xFFFF3D8B);
  static const Color pinkInk = Color(0xFFC4005F);
  static const Color onPink = Color(0xFF07122B); // Text on pink is navy-deep

  // ── Text & Typography ──────────────────────────────────────────────────────
  static const Color ink = navy;
  static const Color textCream = cream;
  static const Color muted = Color(0xA60B1B3F); // Navy at 65% opacity
  static const Color mutedLight = Color(0xB3F6EFE0); // Cream at 70% opacity in dark mode

  // ── Semantic Cards ─────────────────────────────────────────────────────────
  static const Color foundCardBg = creamSurface;
  static const Color foundCardBorder = navy;
  static const Color foundCardText = navy;

  static const Color lostCardBg = navy;
  static const Color lostCardText = cream;

  // ── Status Tokens (semantic chips) ─────────────────────────────────────────
  static const Color success = Color(0xFF059669);
  static const Color successBg = Color(0x22059669);
  static const Color warning = Color(0xFFD97706);
  static const Color warningBg = Color(0x22D97706);
  static const Color error = Color(0xFFDC2626);
  static const Color errorBg = Color(0x22DC2626);
  static const Color info = Color(0xFF2563EB);
  static const Color infoBg = Color(0x222563EB);

  // ── Aliases & Backward-Compatible Mappings ──────────────────────────────────
  static const Color black = navy;
  static const Color white = creamSurface;
  static const Color greyBg = cream;
  static const Color rowBg = creamRow;
  static const Color border = creamBorder;

  static const Color darkBg = navyDeep;
  static const Color darkSurface = navy;
  static const Color darkRow = navyRaised;
  static const Color darkBorder = Color(0xFF233B75);

  static const Color darkTextPrimary = cream;
  static const Color darkTextSecondary = mutedLight;
  static const Color darkTextTertiary = Color(0x80F6EFE0);

  static const Color lime = hotPink;
  static const Color softLime = Color(0xFFFFD4E5);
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

  static const Color errorInk = error;

  static const Color lightBg = cream;
  static const Color lightPanel = creamSurface;
  static const Color lightPanelBorder = creamBorder;
  static const Color lightCard = creamSurface;
  static const Color lightCardHover = creamRow;
  static const Color lightCardSubtle = creamRow;
  static const Color lightSurface = creamSurface;
  static const Color lightBorder = creamBorder;
  static const Color lightTextPrimary = navy;
  static const Color lightTextSecondary = muted;
  static const Color lightTextTertiary = Color(0x800B1B3F);

  static const Color darkPanel = navy;
  static const Color darkCard = navy;
  static const Color darkPanelBorder = darkBorder;
  static const Color darkCardHover = navyRaised;
  static const Color darkCardSubtle = navyRaised;

  static const Color onRose = cream;
  static const Color onCerulean = cream;

  static const List<Color> vibrantPalette = [
    hotPink,
    navy,
    Color(0xFF2563EB),
    Color(0xFF059669),
    Color(0xFFD97706),
  ];

  static Color readable(Color c, Brightness b) {
    if (b == Brightness.dark) return c;
    if (c == hotPink) return pinkInk;
    if (c == success) return const Color(0xFF065F46);
    if (c == warning) return const Color(0xFF92400E);
    if (c == error) return const Color(0xFF991B1B);
    return Color.lerp(c, navy, 0.45)!;
  }
}
