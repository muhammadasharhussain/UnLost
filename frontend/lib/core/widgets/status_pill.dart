// lib/core/widgets/status_pill.dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class StatusPill extends StatelessWidget {
  final String status;
  final String? customLabel;
  final bool isCompact;

  const StatusPill({
    super.key,
    required this.status,
    this.customLabel,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final t = context.text;
    Color bg;
    Color fg;
    IconData icon;
    String label;

    switch (status.toLowerCase()) {
      case 'pending_review':
        bg = AppColors.warningBg;
        fg = AppColors.warning;
        icon = CupertinoIcons.hourglass;
        label = customLabel ?? 'Under review';
        break;
      case 'awaiting_admin':
        bg = AppColors.infoBg;
        fg = AppColors.info;
        icon = CupertinoIcons.shield;
        label = customLabel ?? 'Awaiting admin';
        break;
      case 'passed_to_finder':
        bg = AppColors.infoBg;
        fg = AppColors.info;
        icon = CupertinoIcons.person_crop_circle_badge_checkmark;
        label = customLabel ?? 'Passed to finder';
        break;
      case 'active':
      case 'approved':
        bg = AppColors.successBg;
        fg = AppColors.success;
        icon = CupertinoIcons.checkmark_circle;
        label = customLabel ?? 'Approved';
        break;
      case 'claim_pending':
        bg = AppColors.infoBg;
        fg = AppColors.info;
        icon = CupertinoIcons.doc_text_search;
        label = customLabel ?? 'Claim in review';
        break;
      case 'handover_pending':
        bg = AppColors.warningBg;
        fg = AppColors.warning;
        icon = CupertinoIcons.lock_shield;
        label = customLabel ?? 'Handover pending';
        break;
      case 'resolved':
        bg = AppColors.successBg;
        fg = AppColors.success;
        icon = CupertinoIcons.check_mark_circled;
        label = customLabel ?? 'Returned';
        break;
      case 'rejected':
        bg = AppColors.errorBg;
        fg = AppColors.error;
        icon = CupertinoIcons.xmark_circle;
        label = customLabel ?? 'Rejected';
        break;
      case 'rejected_fake':
        bg = AppColors.errorBg;
        fg = AppColors.error;
        icon = CupertinoIcons.exclamationmark_triangle;
        label = customLabel ?? 'Flagged fake';
        break;
      default:
        bg = brightness == Brightness.dark
            ? AppColors.darkCardSubtle
            : AppColors.lightCardSubtle;
        fg = brightness == Brightness.dark
            ? AppColors.darkTextSecondary
            : AppColors.lightTextSecondary;
        icon = CupertinoIcons.info_circle;
        label = customLabel ?? status;
    }

    final tint = fg;
    fg = AppColors.readable(fg, brightness);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 8 : 12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tint.withValues(alpha: 0.30), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.eyebrow.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}
