// lib/core/theme/app_theme.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';

/// Semantic palette extension for UnLost (Navy / Cream / Hot Pink).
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

  // Semantic readable foreground & chip fill getters
  Color get pinkText => isDark ? AppColors.pinkOnDark : AppColors.pinkInk;
  Color get pinkChipBg => isDark ? AppColors.pinkChipBgDark : AppColors.pinkChipBgLight;
  Color get successInk => isDark ? AppColors.successInkDark : AppColors.successInkLight;
  Color get successChipBg => isDark ? AppColors.successBgDark : AppColors.successBgLight;
  Color get warningInk => isDark ? AppColors.warningInkDark : AppColors.warningInkLight;
  Color get warningChipBg => isDark ? AppColors.warningBgDark : AppColors.warningBgLight;
  Color get errorInk => isDark ? AppColors.errorInkDark : AppColors.errorInkLight;
  Color get errorChipBg => isDark ? AppColors.errorBgDark : AppColors.errorBgLight;
  Color get infoInk => isDark ? AppColors.infoInkDark : AppColors.infoInkLight;
  Color get infoChipBg => isDark ? AppColors.infoBgDark : AppColors.infoBgLight;

  Color get disabledBg => isDark ? AppColors.disabledBgDark : AppColors.disabledBgLight;
  Color get disabledFg => isDark ? AppColors.disabledFgDark : AppColors.disabledFgLight;
  Color get secondaryBtnBg => isDark ? AppColors.navyElevated : AppColors.creamRow;
  Color get secondaryBtnFg => isDark ? AppColors.cream : AppColors.navy;
  Color get secondaryBtnBorder => isDark ? AppColors.darkBorder : AppColors.creamBorder;
  Color get focusRing => isDark ? AppColors.focusRingDark : AppColors.focusRingLight;

  // Compatibility aliases
  Color get mint => pinkText;
  Color get mintInk => pinkText;
  Color get lavender => textDim;
  Color get lavenderSoft => rowBg;
  Color get pink => pinkText;
  Color get pinkInk => pinkText;
  Color get coral => pinkText;
  Color get coralInk => pinkText;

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
    bg: AppColors.cream,
    panel: AppColors.creamSurface,
    panelBorder: AppColors.creamBorder,
    cardTop: AppColors.creamSurface,
    cardBottom: AppColors.creamRow,
    hairline: AppColors.creamBorder,
    rowBg: AppColors.creamRow,
    lime: AppColors.hotPink,
    limeSoft: AppColors.pinkChipBgLight,
    text: AppColors.navy,
    textDim: AppColors.muted,
    textFaint: AppColors.lightTextTertiary,
    tickIdle: AppColors.creamBorder,
    tickActive: AppColors.hotPink,
    circleFill: AppColors.creamRow,
    invertedFill: AppColors.navy,
    invertedText: AppColors.creamSurface,
    shadow: Color(0x140B1B3F),
  );

  static const dark = UnlostPalette(
    isDark: true,
    bg: AppColors.navyDeep,
    panel: AppColors.navy,
    panelBorder: AppColors.darkBorder,
    cardTop: AppColors.navy,
    cardBottom: AppColors.navyRaised,
    hairline: AppColors.darkBorder,
    rowBg: AppColors.navyRaised,
    lime: AppColors.hotPink,
    limeSoft: AppColors.pinkChipBgDark,
    text: AppColors.cream,
    textDim: AppColors.mutedLight,
    textFaint: AppColors.darkTextTertiary,
    tickIdle: AppColors.darkBorder,
    tickActive: AppColors.hotPink,
    circleFill: AppColors.navyRaised,
    invertedFill: AppColors.creamSurface,
    invertedText: AppColors.navy,
    shadow: Color(0x55000000),
  );

  Color get card => isDark ? AppColors.navy : AppColors.creamSurface;
  Color get cardBorder => hairline;
  Color get accentInk => isDark ? AppColors.pinkOnDark : AppColors.pinkInk;
  Color get foundChipBg => AppColors.hotPink;
  Color get foundChipText => AppColors.onPink;
  Color get lostChipBg => isDark ? AppColors.creamSurface : AppColors.navy;
  Color get lostChipText => isDark ? AppColors.navy : AppColors.creamSurface;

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
/// Headings: 28 / 22 / 18 (BricolageGrotesque 700)
/// Body: 15 / 13 (Inter 400-600)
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

  TextStyle get buttonPrimary => TextStyle(
        fontFamily: bodyFamily,
        fontSize: 15,
        height: 22 / 15,
        fontWeight: FontWeight.w600,
        color: palette.invertedText,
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
        fontWeight: FontWeight.w600,
        letterSpacing: 0.8,
        color: palette.textDim,
      );

  TextStyle get eyebrowMint => TextStyle(
        fontFamily: monoFamily,
        fontSize: 11,
        height: 14 / 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
        color: palette.pinkText,
      );

  TextStyle get eyebrowPink => TextStyle(
        fontFamily: monoFamily,
        fontSize: 11,
        height: 14 / 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
        color: palette.pinkText,
      );

  TextStyle get eyebrowLavender => TextStyle(
        fontFamily: monoFamily,
        fontSize: 11,
        height: 14 / 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.8,
        color: palette.textDim,
      );

  TextStyle get eyebrowOnMint => const TextStyle(
        fontFamily: monoFamily,
        fontSize: 11,
        height: 14 / 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
        color: AppColors.onPink,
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
  TextStyle get smallError => smallStrong.copyWith(color: palette.errorInk);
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

  static SystemUiOverlayStyle systemOverlayStyleFor(bool isDark) {
    return SystemUiOverlayStyle(
      statusBarColor: isDark ? AppColors.navyDeep : AppColors.cream,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: isDark ? AppColors.navyDeep : AppColors.cream,
      systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
    );
  }

  static ThemeData _build(UnlostPalette p) {
    final isDark = p.isDark;
    final bg = p.bg;
    final card = p.panel;
    final border = p.hairline;
    final appText = AppText(p);

    final colorScheme = ColorScheme(
      brightness: isDark ? Brightness.dark : Brightness.light,
      primary: isDark ? AppColors.creamSurface : AppColors.navy,
      onPrimary: isDark ? AppColors.navy : AppColors.creamSurface,
      primaryContainer: p.rowBg,
      onPrimaryContainer: p.text,
      secondary: AppColors.hotPink,
      onSecondary: AppColors.onPink,
      secondaryContainer: p.pinkChipBg,
      onSecondaryContainer: p.pinkText,
      error: AppColors.error,
      onError: AppColors.creamSurface,
      errorContainer: p.errorChipBg,
      onErrorContainer: p.errorInk,
      surface: card,
      onSurface: p.text,
      surfaceContainerLowest: bg,
      surfaceContainerLow: card,
      surfaceContainer: card,
      surfaceContainerHigh: p.rowBg,
      surfaceContainerHighest: p.rowBg,
      onSurfaceVariant: p.textDim,
      outline: border,
      outlineVariant: border,
      shadow: p.shadow,
      scrim: const Color(0x9907122B),
      inverseSurface: p.invertedFill,
      onInverseSurface: p.invertedText,
      inversePrimary: isDark ? AppColors.navy : AppColors.creamSurface,
    );

    final inputBorderRadius = BorderRadius.circular(14);

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      primaryColor: colorScheme.primary,
      scaffoldBackgroundColor: bg,
      canvasColor: bg,
      cardColor: card,
      dividerColor: border,
      hoverColor: isDark ? AppColors.hoverDark : AppColors.hoverLight,
      highlightColor: isDark ? AppColors.pressedDark : AppColors.pressedLight,
      focusColor: p.focusRing.withValues(alpha: 0.2),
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
      colorScheme: colorScheme,
      iconTheme: IconThemeData(color: p.text, size: 20),
      primaryIconTheme: IconThemeData(color: p.text, size: 20),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: p.text,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        systemOverlayStyle: systemOverlayStyleFor(isDark),
        iconTheme: IconThemeData(color: p.text, size: 22),
        actionsIconTheme: IconThemeData(color: p.text, size: 22),
        titleTextStyle: appText.h3.copyWith(color: p.text),
      ),
      cardTheme: CardThemeData(
        color: card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: border, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.rowBg,
        hintStyle: appText.bodyMuted,
        labelStyle: appText.smallMuted,
        floatingLabelStyle: appText.smallStrong.copyWith(color: p.pinkText),
        errorStyle: appText.smallError,
        prefixIconColor: p.textDim,
        suffixIconColor: p.textDim,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: inputBorderRadius,
          borderSide: BorderSide(color: border, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: inputBorderRadius,
          borderSide: BorderSide(color: border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: inputBorderRadius,
          borderSide: BorderSide(color: p.focusRing, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: inputBorderRadius,
          borderSide: BorderSide(color: p.errorInk, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: inputBorderRadius,
          borderSide: BorderSide(color: p.errorInk, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: inputBorderRadius,
          borderSide: BorderSide(color: border, width: 1),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.rowBg,
        selectedColor: colorScheme.primary,
        disabledColor: p.disabledBg,
        labelStyle: appText.smallMedium,
        secondaryLabelStyle: appText.smallStrong.copyWith(color: colorScheme.onPrimary),
        side: BorderSide(color: border, width: 1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        checkmarkColor: colorScheme.onPrimary,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      dividerTheme: DividerThemeData(
        color: border,
        thickness: 1,
        space: 1,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: p.textDim,
        textColor: p.text,
        titleTextStyle: appText.bodyMedium,
        subtitleTextStyle: appText.smallMuted,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.text,
          disabledForegroundColor: p.disabledFg,
          textStyle: appText.smallStrong,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          disabledBackgroundColor: p.disabledBg,
          disabledForegroundColor: p.disabledFg,
          elevation: 0,
          textStyle: appText.bodyStrong,
          shape: const StadiumBorder(),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.text,
          disabledForegroundColor: p.disabledFg,
          side: BorderSide(color: border, width: 1.5),
          textStyle: appText.bodyStrong,
          shape: const StadiumBorder(),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.onPink
              : (isDark ? AppColors.cream : AppColors.navy),
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.hotPink
              : p.rowBg,
        ),
        trackOutlineColor: WidgetStateProperty.all(border),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: isDark ? AppColors.hotPink : AppColors.pinkInk,
        linearTrackColor: p.rowBg,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: card,
        modalBackgroundColor: card,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: border,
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
      datePickerTheme: DatePickerThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: colorScheme.primary,
        headerForegroundColor: colorScheme.onPrimary,
        dayForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return colorScheme.onPrimary;
          if (states.contains(WidgetState.disabled)) return p.disabledFg;
          return p.text;
        }),
        dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return colorScheme.primary;
          return Colors.transparent;
        }),
        todayForegroundColor: WidgetStateProperty.all(p.pinkText),
        todayBorder: BorderSide(color: p.pinkText, width: 1.5),
        yearForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return colorScheme.onPrimary;
          return p.text;
        }),
        yearBackgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return colorScheme.primary;
          return Colors.transparent;
        }),
        cancelButtonStyle: TextButton.styleFrom(foregroundColor: p.text),
        confirmButtonStyle: TextButton.styleFrom(foregroundColor: p.pinkText),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: card,
        dialBackgroundColor: p.rowBg,
        dialHandColor: AppColors.hotPink,
        dialTextColor: p.text,
        hourMinuteColor: p.rowBg,
        hourMinuteTextColor: p.text,
        dayPeriodColor: p.rowBg,
        dayPeriodTextColor: p.text,
        entryModeIconColor: p.text,
        helpTextStyle: appText.eyebrow,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: p.invertedFill,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: border, width: 1),
        ),
        textStyle: appText.smallStrong.copyWith(color: p.invertedText),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.invertedFill,
        contentTextStyle: appText.smallMedium.copyWith(color: p.invertedText),
        actionTextColor: isDark ? AppColors.pinkInk : AppColors.hotPink,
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
