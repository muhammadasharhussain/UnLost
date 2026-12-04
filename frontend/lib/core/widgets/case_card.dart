// lib/core/widgets/case_card.dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../constants/categories.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/status_labels.dart';
import '../../data/models/item_model.dart';
import '../case_progress_logic.dart';
import 'case_progress.dart';

/// Clean fintech mobile case card:
/// Rounded 24px, same height, never overlapping.
/// Found = Lime card background, black text.
/// Lost = Black card background, white text.
/// Includes "Case #n", category icon, title, status line, small progress bar, and "Details" white pill.
class CaseCard extends StatefulWidget {
  final ItemModel item;
  final String? viewerId;
  final bool viewerIsAdmin;
  final VoidCallback? onTap;
  final Widget? extra;
  final Widget? footer;

  const CaseCard({
    super.key,
    required this.item,
    this.viewerId,
    this.viewerIsAdmin = false,
    this.onTap,
    this.extra,
    this.footer,
  });

  @override
  State<CaseCard> createState() => _CaseCardState();
}

class _CaseCardState extends State<CaseCard> {
  bool _pressed = false;

  IconData _getCategoryIcon(String catId) {
    try {
      return ItemCategories.getById(catId).icon;
    } catch (_) {
      return CupertinoIcons.tag;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.text;
    final isDark = context.isDarkMode;
    final isFound = widget.item.isFound;

    // Found cards = cream-surface with a navy outline (light) / navyRaised with border (dark)
    // Lost cards = navy with cream text (light) / navyRaised with cream text (dark)
    final onDarkCard = !isFound || isDark;
    final cardBg = isFound
        ? (isDark ? AppColors.navyRaised : AppColors.creamSurface)
        : (isDark ? AppColors.navyRaised : AppColors.navy);
    final primaryTextColor = onDarkCard ? AppColors.cream : AppColors.navy;
    final mutedTextColor = onDarkCard ? AppColors.mutedLight : AppColors.muted;

    final caseNumber = caseNumberLabel(widget.item);

    final progress = progressFor(
      item: widget.item,
      claims: const [],
      viewerId: widget.viewerId ?? '',
      viewerIsAdmin: widget.viewerIsAdmin,
    );

    return AnimatedScale(
      scale: _pressed ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOutCubic,
      child: Container(
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isFound
                ? (isDark ? AppColors.darkBorder : AppColors.navy)
                : (isDark ? AppColors.darkBorder : Colors.transparent),
            width: isFound ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: context.palette.shadow,
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: (h) => setState(() => _pressed = h),
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Top row: Category icon badge + Found/Lost pill + Case #
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: onDarkCard
                              ? AppColors.cream.withValues(alpha: 0.14)
                              : AppColors.navy.withValues(alpha: 0.08),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _getCategoryIcon(widget.item.category),
                          size: 16,
                          color: primaryTextColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: isFound
                              ? (isDark ? AppColors.creamSurface : AppColors.navy)
                              : AppColors.hotPink,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          isFound ? 'FOUND' : 'LOST',
                          style: TextStyle(
                            fontFamily: AppText.monoFamily,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                            color: isFound
                                ? (isDark ? AppColors.navy : AppColors.creamSurface)
                                : AppColors.onPink,
                          ),
                        ),
                      ),
                      if (caseNumber != null) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            caseNumber,
                            textAlign: TextAlign.end,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: AppText.monoFamily,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              fontFeatures: const [FontFeature.tabularFigures()],
                              color: mutedTextColor,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Title (H3 bold)
                  Text(
                    widget.item.title,
                    style: t.h3.copyWith(color: primaryTextColor),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),

                  // Location and time meta line
                  Row(
                    children: [
                      Icon(
                        CupertinoIcons.location,
                        size: 13,
                        color: mutedTextColor,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          widget.item.area,
                          style: t.small.copyWith(color: mutedTextColor),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),

                  if (widget.extra != null) ...[
                    const SizedBox(height: 8),
                    widget.extra!,
                  ],

                  const SizedBox(height: 12),

                  // Progress bar
                  CaseProgressView(
                    progress: progress,
                    item: widget.item,
                    compact: true,
                    onDarkSurface: onDarkCard,
                  ),

                  const SizedBox(height: 10),

                  // Bottom action row: Status info + "Details" white pill button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          friendlyStatusLabel(widget.item.status),
                          style: TextStyle(
                            fontFamily: AppText.monoFamily,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                            color: mutedTextColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: onDarkCard ? AppColors.creamSurface : AppColors.navy,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          'Details',
                          style: TextStyle(
                            fontFamily: AppText.bodyFamily,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: onDarkCard ? AppColors.navy : AppColors.creamSurface,
                          ),
                        ),
                      ),
                    ],
                  ),

                  if (widget.footer != null) ...[
                    const SizedBox(height: 10),
                    widget.footer!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
