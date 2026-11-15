// lib/ui/activity/my_activity_screen.dart
//
// ACTIVITY SCREEN — ORDERED MOBILE SECTIONS:
// 1. Filter Chips: All, Needs action, In progress, Done
// 2. Pickup Code Section: Active handover PIN highlighted in white card with Lime Copy pill
// 3. Needs Action Section: Claims awaiting finder / owner confirmation
// 4. In Progress Section: Active cases grouped by date
// 5. Done Section: Completed handovers and resolved reports

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/list_row.dart';
import '../../core/widgets/section_panel.dart';
import '../../providers/claims_provider.dart';
import '../../providers/items_provider.dart';
import '../claims/finder_claim_confirm_card.dart';
import '../items/item_detail_screen.dart';

class MyActivityScreen extends StatefulWidget {
  const MyActivityScreen({super.key});

  @override
  State<MyActivityScreen> createState() => _MyActivityScreenState();
}

class _MyActivityScreenState extends State<MyActivityScreen> {
  String _activeFilter = 'all'; // all, needs_action, in_progress, done

  Future<void> _reload() async {
    final claimsProv = context.read<ClaimsProvider>();
    final itemsProv = context.read<ItemsProvider>();
    await Future.wait([
      claimsProv.loadMyClaims(),
      itemsProv.loadMyItems(),
    ]);
    if (itemsProv.myItems.isNotEmpty) {
      await claimsProv.loadClaimsForMyItems(itemsProv.myItems);
    }
  }

  @override
  Widget build(BuildContext context) {
    final claimsProv = context.watch<ClaimsProvider>();
    final itemsProv = context.watch<ItemsProvider>();
    final isDark = context.isDarkMode;
    final t = context.text;

    final myItems = itemsProv.myItems;
    final myClaims = claimsProv.myClaims;

    // Active pickup codes
    final activeOtpClaims = myClaims
        .where((c) =>
            (c.status == 'approved' || c.status == 'handover_pending') &&
            c.handoverOtp != null &&
            c.handoverOtp!.isNotEmpty)
        .toList();

    // Needs action
    final incomingClaims = claimsProv.claimsByMyItem.values
        .expand((list) => list)
        .where((c) => c.status == 'passed_to_finder')
        .toList();

    // In progress items
    final inProgressItems =
        myItems.where((i) => !i.isResolved && !i.isRejected).toList();

    // Done items
    final doneItems =
        myItems.where((i) => i.isResolved || i.isRejected).toList();

    // Filter display rules
    final showOtp = _activeFilter == 'all' || _activeFilter == 'needs_action';
    final showNeedsAction =
        _activeFilter == 'all' || _activeFilter == 'needs_action';
    final showInProgress =
        _activeFilter == 'all' || _activeFilter == 'in_progress';
    final showDone = _activeFilter == 'all' || _activeFilter == 'done';

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: RefreshIndicator(
        color: AppColors.black,
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.white,
        onRefresh: () async {
          HapticFeedback.lightImpact();
          await _reload();
        },
        child: ListView(
          physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics()),
          padding: const EdgeInsets.only(top: 8, bottom: 96),
          children: [
            // ── 1. FILTER CHIPS ─────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: [
                    _buildFilterChip('All', 'all'),
                    const SizedBox(width: 6),
                    _buildFilterChip('Needs action', 'needs_action',
                        badgeCount: activeOtpClaims.length + incomingClaims.length),
                    const SizedBox(width: 6),
                    _buildFilterChip('In progress', 'in_progress',
                        badgeCount: inProgressItems.length),
                    const SizedBox(width: 6),
                    _buildFilterChip('Done', 'done',
                        badgeCount: doneItems.length),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 4),

            // ── 2. PICKUP CODE SECTION (HIGHLIGHTED WITH LIME COPY PILL) ─────
            if (showOtp && activeOtpClaims.isNotEmpty)
              SectionPanel(
                title: 'Pickup code ready',
                subtitle: 'Present code to finder during safe handover',
                icon: CupertinoIcons.qrcode,
                revealIndex: 0,
                child: Column(
                  children: [
                    for (final claim in activeOtpClaims) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkRow : AppColors.rowBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.hotPink.withValues(alpha: 0.6),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('HANDOVER PIN', style: t.eyebrow),
                                const SizedBox(height: 4),
                                Text(
                                  claim.handoverOtp ?? '------',
                                  style: t.displayMono.copyWith(
                                    fontSize: 26,
                                    letterSpacing: 4,
                                    color: isDark ? AppColors.cream : AppColors.navy,
                                  ),
                                ),
                              ],
                            ),
                            GestureDetector(
                              onTap: () {
                                HapticFeedback.mediumImpact();
                                Clipboard.setData(ClipboardData(
                                    text: claim.handoverOtp ?? ''));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Pickup code copied to clipboard!'),
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: AppColors.hotPink,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(CupertinoIcons.doc_on_doc,
                                        size: 14, color: AppColors.onPink),
                                    SizedBox(width: 4),
                                    Text(
                                      'Copy',
                                      style: TextStyle(
                                        fontFamily: AppText.bodyFamily,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.onPink,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
                ),
              ),

            // ── 3. NEEDS ACTION SECTION ─────────────────────────────────────
            if (showNeedsAction && incomingClaims.isNotEmpty)
              SectionPanel(
                title: 'Needs your action',
                subtitle: 'Confirm or decline pending claimant matches',
                icon: CupertinoIcons.exclamationmark_triangle_fill,
                revealIndex: 1,
                child: Column(
                  children: [
                    for (final claim in incomingClaims)
                      Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: FinderClaimConfirmCard(
                          claim: claim,
                          onAnswered: (c, isMine) async => _reload(),
                        ),
                      ),
                  ],
                ),
              ),

            // ── 4. IN PROGRESS SECTION ──────────────────────────────────────
            if (showInProgress)
              SectionPanel(
                title: 'In progress',
                subtitle: 'Active cases currently tracked on campus',
                revealIndex: 2,
                child: inProgressItems.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          child: Text('No active cases in progress.', style: t.bodyMuted),
                        ),
                      )
                    : Column(
                        children: [
                          for (int i = 0; i < inProgressItems.length; i++) ...[
                            ListRow(
                              title: inProgressItems[i].title,
                              subtitle:
                                  '${inProgressItems[i].area} • ${DateFormat('MMM d').format(inProgressItems[i].dateTime)}',
                              icon: inProgressItems[i].isFound
                                  ? Icons.check_circle_outline
                                  : Icons.search,
                              iconBg: inProgressItems[i].isFound
                                  ? (isDark ? AppColors.navyRaised : AppColors.creamRow)
                                  : (isDark ? AppColors.navyRaised : AppColors.navy),
                              iconColor: inProgressItems[i].isFound
                                  ? AppColors.hotPink
                                  : AppColors.cream,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ItemDetailScreen(
                                        itemId: inProgressItems[i].id),
                                  ),
                                );
                              },
                            ),
                            if (i < inProgressItems.length - 1)
                              const SizedBox(height: 8),
                          ],
                        ],
                      ),
              ),

            // ── 5. DONE SECTION ─────────────────────────────────────────────
            if (showDone)
              SectionPanel(
                title: 'Done',
                subtitle: 'Resolved campus cases and closed handovers',
                revealIndex: 3,
                child: doneItems.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          child: Text('No resolved cases yet.', style: t.bodyMuted),
                        ),
                      )
                    : Column(
                        children: [
                          for (int i = 0; i < doneItems.length; i++) ...[
                            ListRow(
                              title: doneItems[i].title,
                              subtitle:
                                  '${doneItems[i].status.toUpperCase()} • ${DateFormat('MMM d').format(doneItems[i].dateTime)}',
                              icon: CupertinoIcons.checkmark_seal_fill,
                              iconBg: isDark ? AppColors.navyRaised : AppColors.creamRow,
                              iconColor: AppColors.hotPink,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ItemDetailScreen(
                                        itemId: doneItems[i].id),
                                  ),
                                );
                              },
                            ),
                            if (i < doneItems.length - 1)
                              const SizedBox(height: 8),
                          ],
                        ],
                      ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String id, {int badgeCount = 0}) {
    final isSelected = _activeFilter == id;
    final isDark = context.isDarkMode;
    final p = context.palette;
    final t = context.text;

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _activeFilter = id);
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
                color: Colors.black.withValues(alpha: 0.02),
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
                Text(
                  label,
                  style: t.smallStrong.copyWith(
                    fontSize: 12,
                    color: isSelected
                        ? (isDark ? AppColors.navy : AppColors.creamSurface)
                        : p.text,
                  ),
                ),
                if (badgeCount > 0) ...[
                  const SizedBox(width: 5),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.hotPink : (isDark ? AppColors.darkRow : AppColors.rowBg),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$badgeCount',
                      style: TextStyle(
                        fontFamily: AppText.monoFamily,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: isSelected ? AppColors.onPink : p.text,
                      ),
                    ),
                  ),
                ],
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
}
