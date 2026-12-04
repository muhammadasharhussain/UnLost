// lib/ui/items/item_quick_sheet.dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/custom_button.dart';
import '../../data/models/item_model.dart';
import 'item_detail_screen.dart';

/// Clean fintech bottom sheet quick view:
/// Slides up with title, address/area, status pill, and full-width black "View details" button.
class ItemQuickSheet extends StatelessWidget {
  final ItemModel item;

  const ItemQuickSheet({super.key, required this.item});

  static void show(BuildContext context, ItemModel item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ItemQuickSheet(item: item),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.text;
    final p = context.palette;
    final isFound = item.isFound;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      decoration: BoxDecoration(
        color: p.panel,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: p.hairline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isFound ? AppColors.hotPink : AppColors.navy,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    isFound ? 'FOUND' : 'LOST',
                    style: TextStyle(
                      fontFamily: AppText.monoFamily,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isFound ? AppColors.onPink : AppColors.creamSurface,
                    ),
                  ),
                ),
                Text(
                  item.category.toUpperCase(),
                  style: t.eyebrow,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(item.title, style: t.h2),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(CupertinoIcons.location, size: 14, color: p.textDim),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    item.area,
                    style: t.bodyMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(item.description, style: t.body, maxLines: 3, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 20),
            CustomButton(
              text: 'View details',
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ItemDetailScreen(itemId: item.id)),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
