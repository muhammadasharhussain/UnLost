// lib/ui/home/browse_feed_screen.dart
//
// HOME SCREEN — ORDERED MOBILE SECTIONS:
// 1. Greeting & Bell Header: Student greeting and unread activity alert
// 2. Summary Section: Active cases count with black "Post an item" button
// 3. Your Cases Carousel: Horizontal sliding cards of user cases with "+ New" action
// 4. What Do You Need? Section: Quick reporting rows (I lost something / I found something)
// 5. Recent on Campus Section: Date-grouped rows with horizontal filter chips
// 6. Recently Returned Section: Community reunions feedback rows

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/categories.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_shell.dart';
import '../../core/widgets/beam_search_bar.dart';
import '../../core/widgets/card_carousel.dart';
import '../../core/widgets/case_card.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/date_grouped_list.dart';
import '../../core/widgets/list_row.dart';
import '../../core/widgets/section_panel.dart';
import '../../core/widgets/staggered_reveal.dart';
import '../../data/models/item_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/claims_provider.dart';
import '../../providers/items_provider.dart';
import '../../providers/reviews_provider.dart';
import '../activity/my_activity_screen.dart';
import '../items/item_quick_sheet.dart';
import '../items/post_found_screen.dart';
import '../items/post_lost_screen.dart';
import '../items/see_all_items_screen.dart';

class BrowseFeedScreen extends StatefulWidget {
  final VoidCallback? onSearchTap;

  const BrowseFeedScreen({
    super.key,
    this.onSearchTap,
  });

  @override
  State<BrowseFeedScreen> createState() => _BrowseFeedScreenState();
}

class _BrowseFeedScreenState extends State<BrowseFeedScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'all';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    final itemsProv = context.read<ItemsProvider>();
    final claimsProv = context.read<ClaimsProvider>();
    final reviewsProv = context.read<ReviewsProvider>();

    await Future.wait([
      itemsProv.loadItems(),
      itemsProv.loadMyItems(),
      claimsProv.loadMyClaims(),
      reviewsProv.loadReunions(),
    ]);

    if (itemsProv.myItems.isNotEmpty) {
      await claimsProv.loadClaimsForMyItems(itemsProv.myItems);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final itemsProv = context.watch<ItemsProvider>();
    final reviewsProv = context.watch<ReviewsProvider>();
    final isDark = context.isDarkMode;
    final t = context.text;
    final p = context.palette;

    final userName = auth.currentUser?.name.split(' ').first ?? 'Student';
    final myItems = itemsProv.myItems;
    final allItems = itemsProv.items;

    // Filtered campus feed
    final filteredItems = allItems.where((i) {
      if (_selectedCategory != 'all' && i.category != _selectedCategory) {
        return false;
      }
      return true;
    }).toList();

    // Group recent campus items by date
    final Map<String, List<ItemModel>> dateGrouped = {};
    for (final item in filteredItems.take(10)) {
      final key = DateFormat('yyyy-MM-dd').format(item.dateTime);
      dateGrouped.putIfAbsent(key, () => []).add(item);
    }

    final reunions = reviewsProv.reunions;

    return RefreshIndicator(
      color: p.invertedFill,
      backgroundColor: p.panel,
      onRefresh: () async {
        HapticFeedback.lightImpact();
        await _reload();
      },
      child: ListView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        padding: const EdgeInsets.only(top: 8, bottom: 96),
        children: [
          // ── 1. GREETING & BELL HEADER ──────────────────────────────────────
          StaggeredReveal(
            delay: const Duration(milliseconds: 40),
            slideOffsetY: 10.0,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Good morning, $userName',
                          style: t.h2,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Welcome to UnLost Campus',
                          style: t.smallMuted,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const MyActivityScreen()),
                      );
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: p.panel,
                        shape: BoxShape.circle,
                        border: Border.all(color: p.hairline),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Icon(CupertinoIcons.bell, size: 20, color: p.text),
                          if (myItems.any((i) => i.isClaimPending || i.isHandoverPending))
                            Positioned(
                              top: 8,
                              right: 9,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppColors.hotPink,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),

          // ── READ-ONLY SEARCH BAR (TAPPING OPENS SEARCH TAB) ───────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: BeamSearchBar(
              readOnly: true,
              hint: 'Search lost or found items on campus...',
              onTap: () {
                HapticFeedback.lightImpact();
                widget.onSearchTap?.call();
              },
            ),
          ),
          const SizedBox(height: 6),

          // ── 2. SUMMARY SECTION: CASE COUNT + POST BUTTON ───────────────────
          SectionPanel(
            title: '',
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Active Campus Cases', style: t.smallMuted),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${allItems.length}',
                      style: t.display.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.hotPink,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'LIVE FEED',
                        style: TextStyle(
                          fontFamily: AppText.monoFamily,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onPink,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                CustomButton(
                  text: 'Post an item',
                  icon: CupertinoIcons.plus,
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    _showPostOptions(context);
                  },
                ),
              ],
            ),
          ),

          // ── 3. YOUR CASES CAROUSEL (IF ANY) ────────────────────────────────
          if (myItems.isNotEmpty)
            SectionPanel(
              title: 'Your cases',
              subtitle: '${myItems.length} active on your profile',
              actionLabel: '+ New',
              onActionTap: () => _showPostOptions(context),
              revealIndex: 1,
              child: CardCarousel(
                height: 290,
                children: [
                  for (final item in myItems)
                    CaseCard(
                      item: item,
                      onTap: () => ItemQuickSheet.show(context, item),
                    ),
                ],
              ),
            ),

          // ── 4. WHAT DO YOU NEED? SECTION ───────────────────────────────────
          SectionPanel(
            title: 'What do you need?',
            subtitle: 'Direct campus lost and found reporting',
            revealIndex: 2,
            child: Column(
              children: [
                ListRow(
                  title: 'I lost something',
                  subtitle: 'Report missing belonging to campus finders',
                  icon: CupertinoIcons.search,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PostLostScreen()),
                    );
                  },
                ),
                const SizedBox(height: 8),
                ListRow(
                  title: 'I found something',
                  subtitle: 'Register found item with secure questions',
                  icon: CupertinoIcons.hand_raised_fill,
                  iconBg: p.rowBg,
                  iconColor: p.pinkText,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PostFoundScreen()),
                    );
                  },
                ),
              ],
            ),
          ),

          // ── FILTER CHIPS UNDER SECTION HEADER ─────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  _buildFilterChip('All', 'all'),
                  for (final cat in ItemCategories.all) ...[
                    const SizedBox(width: 6),
                    _buildFilterChip(cat.name, cat.id, icon: cat.icon),
                  ],
                ],
              ),
            ),
          ),

          // ── 5. RECENT ON CAMPUS (DATE-GROUPED LIST) ────────────────────────
          SectionPanel(
            title: 'Recent on campus',
            subtitle: 'Latest items found or reported lost',
            actionLabel: 'See all',
            onActionTap: () {
              HapticFeedback.lightImpact();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SeeAllItemsScreen(
                    title: 'All Campus Items',
                    items: allItems,
                  ),
                ),
              );
            },
            revealIndex: 3,
            child: dateGrouped.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text('No campus items in this category yet.', style: t.bodyMuted),
                    ),
                  )
                : Column(
                    children: [
                      for (final entry in dateGrouped.entries) ...[
                        DateGroupedSection(
                          date: DateTime.parse(entry.key),
                          statusSummary: '${entry.value.length} items',
                          items: entry.value,
                          onItemTap: (item) => ItemQuickSheet.show(context, item),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ],
                  ),
          ),

          // ── 6. RECENTLY RETURNED ROWS ──────────────────────────────────────
          if (reunions.isNotEmpty)
            SectionPanel(
              title: 'Recently returned',
              subtitle: 'Campus items reunited with their owners',
              revealIndex: 4,
              child: Column(
                children: [
                  for (final r in reunions.take(3)) ...[
                    ListRow(
                      title: '${r.publicName} reunited',
                      subtitle: r.comment.isNotEmpty ? r.comment : 'Safe handover completed',
                      icon: CupertinoIcons.checkmark_seal_fill,
                      iconBg: isDark ? AppColors.navyRaised : AppColors.creamRow,
                      iconColor: p.pinkText,
                      showChevron: false,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(CupertinoIcons.star_fill, size: 12, color: p.pinkText),
                          const SizedBox(width: 4),
                          Text('${r.rating}', style: t.smallStrong),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String id, {IconData? icon}) {
    final isSelected = _selectedCategory == id;
    final isDark = context.isDarkMode;
    final p = context.palette;
    final t = context.text;

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _selectedCategory = id);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? AppColors.creamSurface : AppColors.navy)
              : (isDark ? AppColors.navyRaised : AppColors.creamSurface),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? (isDark ? AppColors.creamSurface : AppColors.navy)
                : p.hairline,
          ),
          boxShadow: [
            if (!isSelected)
              BoxShadow(
                color: p.shadow,
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: 13,
                    color: isSelected
                        ? (isDark ? AppColors.navy : AppColors.creamSurface)
                        : p.text,
                  ),
                  const SizedBox(width: 5),
                ],
                Text(
                  label,
                  style: t.smallStrong.copyWith(
                    fontSize: 12,
                    color: isSelected
                        ? (isDark ? AppColors.navy : AppColors.creamSurface)
                        : p.text,
                  ),
                ),
                if (isSelected && id != 'all') ...[
                  const SizedBox(width: 4),
                  Icon(
                    CupertinoIcons.xmark,
                    size: 11,
                    color: isDark ? AppColors.navy : AppColors.creamSurface,
                  ),
                ],
              ],
            ),
            if (isSelected) ...[
              const SizedBox(height: 2),
              Container(
                height: 2,
                width: 16,
                decoration: BoxDecoration(
                  color: AppColors.hotPink,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showPostOptions(BuildContext context) {
    HapticFeedback.lightImpact();
    AppShell.showPostChooser(context);
  }
}
