// lib/core/widgets/trust_strip.dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// A row of 20 thin vertical notches, lit up to the score (hot pink for lit,
/// hairline border for unlit), with the score numeral beside it in mono font.
class TrustStrip extends StatelessWidget {
  final int score;
  final bool showNumber;
  final double height;

  const TrustStrip({
    super.key,
    required this.score,
    this.showNumber = true,
    this.height = 20,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final dark = p.isDark;
    final litColor = dark ? AppColors.hotPink : AppColors.pinkInk;
    final unlitColor = p.hairline;

    final clamped = score.clamp(0, 100);
    final litNotches = (clamped / 5).round();

    return Semantics(
      label: 'Trust score $clamped out of 100',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(20, (index) {
              final isLit = index < litNotches;
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 1.5),
                width: 3.0,
                height: height,
                decoration: BoxDecoration(
                  color: isLit ? litColor : unlitColor,
                  borderRadius: BorderRadius.circular(1.5),
                ),
              );
            }),
          ),
          if (showNumber) ...[
            const SizedBox(width: 12),
            Text(
              '$clamped',
              style: t.h2Mono,
            ),
          ],
        ],
      ),
    );
  }
}
