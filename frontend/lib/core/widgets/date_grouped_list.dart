// lib/core/widgets/date_grouped_list.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../../data/models/item_model.dart';
import 'list_row.dart';

/// Clean fintech date-grouped section:
/// Header with date and total/status label, then rows (icon, title, time, and lime/status pill).
class DateGroupedSection extends StatelessWidget {
  final DateTime date;
  final String? statusSummary;
  final List<ItemModel> items;
  final void Function(ItemModel item)? onItemTap;

  const DateGroupedSection({
    super.key,
    required this.date,
    this.statusSummary,
    required this.items,
    this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.text;
    final isDark = context.isDarkMode;
    final dateStr = DateFormat('MMMM d, yyyy').format(date);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Date Header Row
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                dateStr,
                style: t.smallStrong.copyWith(
                  color: isDark ? AppColors.white : AppColors.black,
                ),
              ),
              if (statusSummary != null)
                Text(
                  statusSummary!,
                  style: t.eyebrow.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        // Item rows
        for (int i = 0; i < items.length; i++) ...[
          _buildItemRow(context, items[i]),
          if (i < items.length - 1) const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _buildItemRow(BuildContext context, ItemModel item) {
    final isFound = item.isFound;
    final timeStr = DateFormat('h:mm a').format(item.dateTime);

    return ListRow(
      title: item.title,
      subtitle: '$timeStr • ${item.area}',
      icon: isFound ? Icons.check_circle_outline : Icons.search,
      iconColor: isFound ? AppColors.black : AppColors.white,
      iconBg: isFound ? AppColors.lime : AppColors.black,
      onTap: () => onItemTap?.call(item),
      showChevron: false,
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isFound ? AppColors.lime : AppColors.black,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          isFound ? 'FOUND' : 'LOST',
          style: TextStyle(
            fontFamily: AppText.monoFamily,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: isFound ? AppColors.black : AppColors.white,
          ),
        ),
      ),
    );
  }
}
