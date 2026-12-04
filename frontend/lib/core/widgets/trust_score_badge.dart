// lib/core/widgets/trust_score_badge.dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class TrustScoreBadge extends StatelessWidget {
  final int score;
  final bool showProgress;
  final bool isCompact;

  const TrustScoreBadge({
    super.key,
    required this.score,
    this.showProgress = false,
    this.isCompact = false,
  });

  String get label {
    if (score >= 80) return 'Trusted';
    if (score >= 50) return 'Building trust';
    return 'New account';
  }

  Color get baseColor {
    if (score >= 80) return AppColors.success;
    if (score >= 50) return AppColors.info;
    return AppColors.warning;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.text;
    final brightness = Theme.of(context).brightness;
    final color = AppColors.readable(baseColor, brightness);
    final bgColor = AppColors.chipBg(baseColor, brightness);

    if (!showProgress) {
      return Container(
        padding: EdgeInsets.symmetric(
          horizontal: isCompact ? 8 : 12,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              score >= 80
                  ? CupertinoIcons.checkmark_seal
                  : CupertinoIcons.shield,
              size: 16,
              color: color,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                '$label ($score)',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.eyebrow.copyWith(color: color),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  score >= 80
                      ? CupertinoIcons.checkmark_seal
                      : CupertinoIcons.shield,
                  size: 20,
                  color: color,
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: t.smallStrong.copyWith(color: color),
                ),
              ],
            ),
            Text(
              '$score / 100',
              style: t.smallMono,
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: score / 100.0,
            minHeight: 6,
            backgroundColor: color.withValues(alpha: 0.15),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
