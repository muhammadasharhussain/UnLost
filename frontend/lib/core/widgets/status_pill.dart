// lib/core/widgets/status_pill.dart
import 'package:flutter/cupertino.dart';
import '../theme/app_theme.dart';
import '../utils/status_labels.dart';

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
    final p = context.palette;
    final t = context.text;
    Color bg;
    Color fg;
    IconData icon;

    switch (status.toLowerCase()) {
      case 'pending_review':
        bg = p.warningChipBg;
        fg = p.warningInk;
        icon = CupertinoIcons.hourglass;
        break;
      case 'awaiting_admin':
        bg = p.infoChipBg;
        fg = p.infoInk;
        icon = CupertinoIcons.shield;
        break;
      case 'passed_to_finder':
        bg = p.infoChipBg;
        fg = p.infoInk;
        icon = CupertinoIcons.person_crop_circle_badge_checkmark;
        break;
      case 'active':
      case 'approved':
        bg = p.successChipBg;
        fg = p.successInk;
        icon = CupertinoIcons.checkmark_circle;
        break;
      case 'claim_pending':
        bg = p.infoChipBg;
        fg = p.infoInk;
        icon = CupertinoIcons.doc_text_search;
        break;
      case 'handover_pending':
        bg = p.warningChipBg;
        fg = p.warningInk;
        icon = CupertinoIcons.lock_shield;
        break;
      case 'resolved':
        bg = p.successChipBg;
        fg = p.successInk;
        icon = CupertinoIcons.check_mark_circled;
        break;
      case 'rejected':
      case 'closed_other_approved':
        bg = p.errorChipBg;
        fg = p.errorInk;
        icon = CupertinoIcons.xmark_circle;
        break;
      case 'rejected_fake':
        bg = p.errorChipBg;
        fg = p.errorInk;
        icon = CupertinoIcons.exclamationmark_triangle;
        break;
      default:
        bg = p.rowBg;
        fg = p.textDim;
        icon = CupertinoIcons.info_circle;
    }

    final label = customLabel ?? friendlyStatusLabel(status);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 8 : 12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: t.eyebrow.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}
