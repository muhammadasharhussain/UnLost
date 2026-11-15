// lib/core/widgets/app_backdrop.dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Clean fintech page backdrop.
/// Solid neutral grey #F2F3F5 in light mode (no noise, no grid pattern, no texture),
/// #0F1011 in dark mode.
class AppBackdrop extends StatelessWidget {
  final Widget child;

  const AppBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    return ColoredBox(
      color: isDark ? AppColors.darkBg : AppColors.greyBg,
      child: child,
    );
  }
}
