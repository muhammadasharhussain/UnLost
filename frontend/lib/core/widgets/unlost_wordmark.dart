// lib/core/widgets/unlost_wordmark.dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class UnlostWordmark extends StatelessWidget {
  final double fontSize;
  final bool animate;
  final bool showIcon;
  final bool forceNavyContext;

  const UnlostWordmark({
    super.key,
    this.fontSize = 22,
    this.animate = false,
    this.showIcon = true,
    this.forceNavyContext = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark || forceNavyContext;
    final dotColor = AppColors.hotPink;
    final textColor = isDark ? AppColors.cream : AppColors.navy;

    return Semantics(
      label: 'UnLost',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              'UnLost',
              style: TextStyle(
                fontFamily: AppText.displayFamily,
                fontSize: fontSize,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
                color: textColor,
              ),
            ),
            if (showIcon)
              Container(
                width: fontSize * 0.28,
                height: fontSize * 0.28,
                margin: const EdgeInsets.only(left: 2),
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
