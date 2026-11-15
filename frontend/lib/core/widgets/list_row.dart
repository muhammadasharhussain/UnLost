// lib/core/widgets/list_row.dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Clean fintech list row:
/// Grouped on row surface (#F3F4F6), rounded 16px.
/// Round icon on the left, label and optional subtitle, chevron or custom trailing on the right.
class ListRow extends StatefulWidget {
  final IconData? icon;
  final Widget? leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showChevron;
  final Color? iconColor;
  final Color? iconBg;
  final Color? titleColor;

  const ListRow({
    super.key,
    this.icon,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.showChevron = true,
    this.iconColor,
    this.iconBg,
    this.titleColor,
  });

  @override
  State<ListRow> createState() => _ListRowState();
}

class _ListRowState extends State<ListRow> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final t = context.text;
    final p = context.palette;

    final defaultIconBg = isDark ? AppColors.navyRaised : AppColors.creamSurface;
    final defaultIconColor = isDark ? AppColors.cream : AppColors.navy;

    return AnimatedScale(
      scale: _pressed ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOutCubic,
      child: Material(
        color: isDark ? AppColors.navyRaised : AppColors.creamRow,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: widget.onTap,
          onHighlightChanged: (h) => setState(() => _pressed = h),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                if (widget.leading != null)
                  widget.leading!
                else if (widget.icon != null)
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: widget.iconBg ?? defaultIconBg,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      widget.icon,
                      size: 18,
                      color: widget.iconColor ?? defaultIconColor,
                    ),
                  ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.title,
                        style: t.bodyStrong.copyWith(
                          color: widget.titleColor ?? p.text,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (widget.subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          widget.subtitle!,
                          style: t.smallMuted,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                if (widget.trailing != null)
                  widget.trailing!
                else if (widget.showChevron)
                  Icon(
                    CupertinoIcons.chevron_right,
                    size: 16,
                    color: p.textDim,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
