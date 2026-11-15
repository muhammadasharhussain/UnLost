// lib/ui/items/see_all_items_screen.dart
//
// SEE ALL ITEMS SCREEN — ORDERED MOBILE SECTIONS:
// 1. Filter Chips: Horizontal category filter chips
// 2. Items List: Vertical list of case cards

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/constants/categories.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/case_card.dart';
import '../../core/widgets/section_panel.dart';
import '../../data/models/item_model.dart';
import '../../providers/auth_provider.dart';
import 'item_detail_screen.dart';

class SeeAllItemsScreen extends StatefulWidget {
  final String title;
  final List<ItemModel> items;

  const SeeAllItemsScreen({
    super.key,
    required this.title,
    required this.items,
  });

  @override
  State<SeeAllItemsScreen> createState() => _SeeAllItemsScreenState();
}

class _SeeAllItemsScreenState extends State<SeeAllItemsScreen> {
  String _selectedCategory = 'all';

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final viewerId = auth.currentUser?.id ?? '';
    final isAdmin = auth.currentUser?.isAdmin == true;
    final t = context.text;

    final filtered = _selectedCategory == 'all'
        ? widget.items
        : widget.items.where((i) => i.category == _selectedCategory).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(widget.title, style: t.h3),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(CupertinoIcons.arrow_left),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(top: 8, bottom: 24),
        children: [
          // ── SECTION 1: FILTER CHIPS ───────────────────────────────────
          SectionPanel(
            title: 'Filter by Category',
            subtitle: '${filtered.length} items available',
            revealIndex: 0,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  _buildFilterChip(
                    label: 'All Items',
                    isSelected: _selectedCategory == 'all',
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedCategory = 'all');
                    },
                  ),
                  for (final cat in ItemCategories.all) ...[
                    const SizedBox(width: 6),
                    _buildFilterChip(
                      label: cat.name,
                      icon: cat.icon,
                      isSelected: _selectedCategory == cat.id,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedCategory = cat.id);
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),

          // ── SECTION 2: ITEMS LIST ─────────────────────────────────────
          if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Text('No items in this category', style: t.smallMuted),
              ),
            )
          else
            for (int i = 0; i < filtered.length; i++)
              Container(
                margin:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: CaseCard(
                  item: filtered[i],
                  viewerId: viewerId,
                  viewerIsAdmin: isAdmin,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ItemDetailScreen(itemId: filtered[i].id),
                      ),
                    );
                  },
                ),
              ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    IconData? icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final t = context.text;
    final p = context.palette;
    final isDark = context.isDarkMode;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? AppColors.creamSurface : AppColors.navy)
              : (isDark ? AppColors.navyRaised : AppColors.creamRow),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? Colors.transparent : p.hairline,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 12,
                color: isSelected
                    ? (isDark ? AppColors.navy : AppColors.creamSurface)
                    : p.text,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: isSelected
                  ? t.captionDim.copyWith(
                      color: isDark ? AppColors.navy : AppColors.creamSurface,
                      fontWeight: FontWeight.w700,
                    )
                  : t.captionDim.copyWith(
                      color: p.text,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
