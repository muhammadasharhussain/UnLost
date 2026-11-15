// lib/core/theme/app_theme.dart
import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Semantic palette extension for Unlost (Mobile Neobank theme).
@immutable
class UnlostPalette extends ThemeExtension<UnlostPalette> {
  final bool isDark;
  final Color bg;
  final Color panel;
  final Color panelBorder;
  final Color cardTop;
  final Color cardBottom;
  final Color hairline;
  final Color rowBg;
  final Color lime;
  final Color limeSoft;
  final Color text;
  final Color textDim;
  final Color textFaint;
  final Color tickIdle;
  final Color tickActive;
  final Color circleFill;
  final Color invertedFill;
  final Color invertedText;
  final Color shadow;

  // Compatibility aliases
  Color get mint => lime;
  Color get mintInk => AppColors.ink;
  Color get lavender => textDim;
  Color get lavenderSoft => rowBg;
  Color get pink => lime;
  Color get pinkInk => AppColors.ink;
  Color get coral => lime;
  Color get coralInk => AppColors.ink;

  const UnlostPalette({
    required this.isDark,
    required this.bg,
    required this.panel,
    required this.panelBorder,
    required this.cardTop,
    required this.cardBottom,
    required this.hairline,
    required this.rowBg,
    required this.lime,
    required this.limeSoft,
    required this.text,
    required this.textDim,
    required this.textFaint,
    required this.tickIdle,
    required this.tickActive,
    required this.circleFill,
    required this.invertedFill,
    required this.invertedText,
    required this.shadow,
  });

  static const light = UnlostPalette(
    isDark: false,
    bg: AppColors.greyBg,
    panel: AppColors.white,
    panelBorder: AppColors.border,
    cardTop: AppColors.white,
    cardBottom: AppColors.rowBg,
    hairline: AppColors.border,
    rowBg: AppColors.rowBg,
    lime: AppColors.lime,
    limeSoft: AppColors.softLime,
    text: AppColors.ink,
    textDim: AppColors.muted,
    textFaint: AppColors.mutedLight,
    tickIdle: Color(0xFFE5E7EB),
    tickActive: AppColors.lime,
    circleFill: AppColors.rowBg,
    invertedFill: AppColors.black,
    invertedText: AppColors.white,
    shadow: Color(0x0A000000),
  );

  static const dark = UnlostPalette(
    isDark: true,
    bg: AppColors.darkBg,
    panel: AppColors.darkSurface,
    panelBorder: AppColors.darkBorder,
    cardTop: AppColors.darkSurface,
    cardBottom: AppColors.darkRow,
    hairline: AppColors.darkBorder,
    rowBg: AppColors.darkRow,
    lime: AppColors.lime,
    limeSoft: AppColors.softLime,
    text: AppColors.darkTextPrimary,
    textDim: AppColors.darkTextSecondary,
    textFaint: AppColors.darkTextTertiary,
    tickIdle: Color(0xFF2F3136),
    tickActive: AppColors.lime,
    circleFill: AppColors.darkRow,
    invertedFill: AppColors.white,
    invertedText: AppColors.black,
    shadow: Color(0x40000000),
  );

  Color get card => isDark ? AppColors.darkSurface : AppColors.white;
  Color get cardBorder => hairline;
  Color get accentInk => AppColors.ink;
  Color get foundChipBg => AppColors.lime;
  Color get foundChipText => AppColors.black;
  Color get lostChipBg => isDark ? AppColors.white : AppColors.black;
  Color get lostChipText => isDark ? AppColors.black : AppColors.white;

  @override
  UnlostPalette copyWith({bool? isDark}) =>
      isDark == true ? dark : (isDark == false ? light : this);

  @override
  UnlostPalette lerp(ThemeExtension<UnlostPalette>? other, double t) {
    if (other is! UnlostPalette) return this;
    return t < 0.5 ? this : other;
  }
}

/// Strict unified typography scale:
/// Headings: 28 / 22 / 18 (BricolageGrotesque / SpaceGrotesk 600-700)
/// Body: 15 / 13 (Inter 400-500)
/// Eyebrow / Codes: 11 / Tabular mono
class AppText {
  static const String displayFamily = 'BricolageGrotesque';
  static const String bodyFamily = 'Inter';
  static const String monoFamily = 'JetBrainsMono';
  static const String brandFamily = 'BricolageGrotesque';

  static const Set<String> allowedFamilies = {
    displayFamily,
    bodyFamily,
    monoFamily,
    'SpaceGrotesk',
    'InstrumentSans',
    'Unbounded',
  };

  static const List<double> allowedFontSizes = [
    40.0,
    28.0,
    22.0,
    18.0,
    15.0,
    13.0,
    11.0,
  ];

  final UnlostPalette palette;
  const AppText(this.palette);

  // ── 1. Display (40) ───────────────────────────────────────────────────────
  TextStyle get display => TextStyle(
        fontFamily: displayFamily,
        fontSize: 40,
        height: 1.15,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
        color: palette.text,
      );

  TextStyle get displayMono => TextStyle(
        fontFamily: monoFamily,
        fontSize: 40,
        height: 1.15,
        fontWeight: FontWeight.w600,
        fontFeatures: const [FontFeature.tabularFigures()],
        color: palette.text,
      );

  // ── 2. H1 (28 / 34) ───────────────────────────────────────────────────────
  TextStyle get h1 => TextStyle(
        fontFamily: displayFamily,
        fontSize: 28,
        height: 34 / 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: palette.text,
      );

  TextStyle get h1Mono => TextStyle(
        fontFamily: monoFamily,
        fontSize: 28,
        height: 34 / 28,
        fontWeight: FontWeight.w600,
        fontFeatures: const [FontFeature.tabularFigures()],
        color: palette.text,
      );

  // ── 3. H2 (22 / 28) ───────────────────────────────────────────────────────
  TextStyle get h2 => TextStyle(
        fontFamily: displayFamily,
        fontSize: 22,
        height: 28 / 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: palette.text,
      );

  TextStyle get h2Mono => TextStyle(
        fontFamily: monoFamily,
        fontSize: 22,
        height: 28 / 22,
        fontWeight: FontWeight.w600,
        fontFeatures: const [FontFeature.tabularFigures()],
        color: palette.text,
      );

  // ── 4. H3 (18 / 24) — Card Title / Section Title ──────────────────────────
  TextStyle get h3 => TextStyle(
        fontFamily: displayFamily,
        fontSize: 18,
        height: 24 / 18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: palette.text,
      );

  // ── 5. Body (15 / 22) ─────────────────────────────────────────────────────
  TextStyle get body => TextStyle(
        fontFamily: bodyFamily,
        fontSize: 15,
        height: 22 / 15,
        fontWeight: FontWeight.w400,
        color: palette.text,
      );

  TextStyle get bodyMuted => TextStyle(
        fontFamily: bodyFamily,
        fontSize: 15,
        height: 22 / 15,
        fontWeight: FontWeight.w400,
        color: palette.textDim,
      );

  TextStyle get bodyMedium => TextStyle(
        fontFamily: bodyFamily,
        fontSize: 15,
        height: 22 / 15,
        fontWeight: FontWeight.w500,
        color: palette.text,
      );

  TextStyle get bodyStrong => TextStyle(
        fontFamily: bodyFamily,
        fontSize: 15,
        height: 22 / 15,
        fontWeight: FontWeight.w600,
        color: palette.text,
      );

  TextStyle get buttonPrimary => const TextStyle(
        fontFamily: bodyFamily,
        fontSize: 15,
        height: 22 / 15,
        fontWeight: FontWeight.w600,
        color: AppColors.white,
      );

  // ── 6. Small (13 / 18) ────────────────────────────────────────────────────
  TextStyle get small => TextStyle(
        fontFamily: bodyFamily,
        fontSize: 13,
        height: 18 / 13,
        fontWeight: FontWeight.w400,
        color: palette.text,
      );

  TextStyle get smallMuted => TextStyle(
        fontFamily: bodyFamily,
        fontSize: 13,
        height: 18 / 13,
        fontWeight: FontWeight.w400,
        color: palette.textDim,
      );

  TextStyle get smallMedium => TextStyle(
        fontFamily: bodyFamily,
        fontSize: 13,
        height: 18 / 13,
        fontWeight: FontWeight.w500,
        color: palette.text,
      );

  TextStyle get smallStrong => TextStyle(
        fontFamily: bodyFamily,
        fontSize: 13,
        height: 18 / 13,
        fontWeight: FontWeight.w600,
        color: palette.text,
      );

  TextStyle get smallMono => TextStyle(
        fontFamily: monoFamily,
        fontSize: 13,
        height: 18 / 13,
        fontWeight: FontWeight.w500,
        fontFeatures: const [FontFeature.tabularFigures()],
        color: palette.text,
      );

  // ── 7. Eyebrow (11 / 14, uppercase) ───────────────────────────────────────
  TextStyle get eyebrow => TextStyle(
        fontFamily: monoFamily,
        fontSize: 11,
        height: 14 / 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.8,
        color: palette.textDim,
      );

  TextStyle get eyebrowMint => TextStyle(
        fontFamily: monoFamily,
        fontSize: 11,
        height: 14 / 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.8,
        color: palette.lime,
      );

  TextStyle get eyebrowPink => TextStyle(
        fontFamily: monoFamily,
        fontSize: 11,
        height: 14 / 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.8,
        color: AppColors.hotPink,
      );

  TextStyle get eyebrowLavender => TextStyle(
        fontFamily: monoFamily,
        fontSize: 11,
        height: 14 / 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.8,
        color: palette.textDim,
      );

  TextStyle get eyebrowOnMint => TextStyle(
        fontFamily: monoFamily,
        fontSize: 11,
        height: 14 / 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
        color: palette.isDark ? AppColors.cream : AppColors.navy,
      );

  // ── Brand Wordmark: UnLost ────────────────────────────────────────────────
  static Widget wordmark({double size = 22, Color? color}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          'UnLost',
          style: TextStyle(
            fontFamily: displayFamily,
            fontSize: size,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            color: color ?? AppColors.navy,
          ),
        ),
        Container(
          width: size * 0.28,
          height: size * 0.28,
          margin: const EdgeInsets.only(left: 2),
          decoration: const BoxDecoration(
            color: AppColors.hotPink,
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }

  // Aliases for convenience across screens
  TextStyle get caption => smallMuted;
  TextStyle get captionDim => smallMuted;
  TextStyle get captionMint => eyebrowMint;
  TextStyle get captionLavender => eyebrowLavender;
  TextStyle get monoSmall => smallMono;
  TextStyle get smallError => small.copyWith(color: AppColors.error);
}

extension UnlostThemeContext on BuildContext {
  UnlostPalette get palette =>
      Theme.of(this).extension<UnlostPalette>() ?? UnlostPalette.light;
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
  AppText get text => AppText(palette);
  TextTheme get textTheme => Theme.of(this).textTheme;
}

class AppTheme {
  static const String fontFamily = AppText.bodyFamily;
  static const String displayFontFamily = AppText.displayFamily;
  static const String monoFontFamily = AppText.monoFamily;
  static const String brandFontFamily = AppText.brandFamily;

  static ThemeData light() => _build(UnlostPalette.light);
  static ThemeData dark() => _build(UnlostPalette.dark);

  static ThemeData _build(UnlostPalette p) {
    final isDark = p.isDark;
    final bg = p.bg;
    final card = p.card;
    final border = p.hairline;
    final appText = AppText(p);

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      primaryColor: AppColors.black,
      scaffoldBackgroundColor: bg,
      canvasColor: bg,
      extensions: [p],
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: _SlideUpFadePageTransitionsBuilder(),
          TargetPlatform.iOS: _SlideUpFadePageTransitionsBuilder(),
          TargetPlatform.macOS: _SlideUpFadePageTransitionsBuilder(),
          TargetPlatform.windows: _SlideUpFadePageTransitionsBuilder(),
          TargetPlatform.linux: _SlideUpFadePageTransitionsBuilder(),
        },
      ),
      colorScheme: ColorScheme(
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: isDark ? AppColors.white : AppColors.black,
        onPrimary: isDark ? AppColors.black : AppColors.white,
        primaryContainer: isDark ? AppColors.darkRow : AppColors.rowBg,
        onPrimaryContainer: isDark ? AppColors.white : AppColors.black,
        secondary: AppColors.lime,
        onSecondary: AppColors.black,
        secondaryContainer: isDark ? AppColors.darkSurface : AppColors.rowBg,
        onSecondaryContainer: isDark ? AppColors.white : AppColors.black,
        error: AppColors.error,
        onError: AppColors.white,
        surface: card,
        onSurface: p.text,
        surfaceContainerHighest: p.rowBg,
        outline: border,
        outlineVariant: p.hairline,
        shadow: p.shadow,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: p.text, size: 20),
        titleTextStyle: appText.h3,
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: border, width: 1),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: p.textDim,
        textColor: p.text,
        titleTextStyle: appText.bodyMedium,
        subtitleTextStyle: appText.smallMuted,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? (isDark ? AppColors.navyDeep : AppColors.creamSurface)
              : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.hotPink
              : border,
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.hotPink,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: appText.h3,
        contentTextStyle: appText.bodyMuted,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: border, width: 1),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.black,
        contentTextStyle: const TextStyle(
          color: AppColors.white,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        shape: StadiumBorder(side: BorderSide(color: border, width: 1)),
      ),
      textTheme: TextTheme(
        displayLarge: appText.display,
        displayMedium: appText.h1,
        displaySmall: appText.h2,
        headlineLarge: appText.h1,
        headlineMedium: appText.h2,
        headlineSmall: appText.h3,
        titleLarge: appText.h3,
        titleMedium: appText.bodyMedium,
        titleSmall: appText.smallMedium,
        bodyLarge: appText.body,
        bodyMedium: appText.bodyMuted,
        bodySmall: appText.smallMuted,
        labelLarge: appText.eyebrow,
        labelMedium: appText.eyebrow,
        labelSmall: appText.eyebrow,
      ),
    );
  }
}

/// Custom route transition: slide from right with fade (250ms easeOutCubic).
class _SlideUpFadePageTransitionsBuilder extends PageTransitionsBuilder {
  const _SlideUpFadePageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) {
      return child;
    }
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.06, 0),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
