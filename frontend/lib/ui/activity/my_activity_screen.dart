// lib/ui/activity/my_activity_screen.dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/card_carousel.dart';
import '../../core/widgets/case_card.dart';
import '../../core/widgets/list_row.dart';
import '../../core/widgets/section_panel.dart';
import '../../data/models/claim_model.dart';
import '../../data/models/item_model.dart';
import '../../providers/auth_provider.dart';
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
  int _activeSegment = 0; // 0 = My posts, 1 = My claims

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reload());
  }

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
    final auth = context.watch<AuthProvider>();
    final currentUserId = auth.currentUser?.id ?? '';
    final isDark = context.isDarkMode;
    final t = context.text;
    final p = context.palette;

    // Sort newest first
    final myPosts = List<ItemModel>.from(itemsProv.myItems)
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));

    final myClaims = List<ClaimModel>.from(claimsProv.myClaims)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    // Pickup codes ready for current user (from my claims)
    final activeOtpClaims = myClaims
        .where((c) =>
            (c.status == 'approved' || c.status == 'handover_pending') &&
            c.handoverOtp != null &&
            c.handoverOtp!.isNotEmpty)
        .toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: RefreshIndicator(
        color: AppColors.navy,
        backgroundColor: isDark ? AppColors.navyDeep : AppColors.creamSurface,
        onRefresh: () async {
          HapticFeedback.lightImpact();
          await _reload();
        },
        child: ListView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: const EdgeInsets.only(top: 12, bottom: 96),
          children: [
            // ── TOP SEGMENTED CONTROL: "My posts" / "My claims" ──────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                height: 44,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.navyRaised : AppColors.creamRow,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: p.hairline),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _activeSegment = 0);
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: _activeSegment == 0
                                ? (isDark ? AppColors.creamSurface : AppColors.navy)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'My posts (${myPosts.length})',
                            style: t.smallStrong.copyWith(
                              fontSize: 13,
                              color: _activeSegment == 0
                                  ? (isDark ? AppColors.navy : AppColors.creamSurface)
                                  : p.text,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _activeSegment = 1);
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: _activeSegment == 1
                                ? (isDark ? AppColors.creamSurface : AppColors.navy)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'My claims (${myClaims.length})',
                            style: t.smallStrong.copyWith(
                              fontSize: 13,
                              color: _activeSegment == 1
                                  ? (isDark ? AppColors.navy : AppColors.creamSurface)
                                  : p.text,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // ── HIGHLIGHTED PICKUP CODE SECTION WITH COPY BUTTON ─────
            if (activeOtpClaims.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SectionPanel(
                  title: 'Pickup code ready',
                  subtitle: 'Show code to finder during safe physical handover',
                  icon: CupertinoIcons.qrcode,
                  revealIndex: 0,
                  child: Column(
                    children: [
                      for (final claim in activeOtpClaims) ...[
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.navyDeep : AppColors.creamSurface,
                            borderRadius: BorderRadius.circular(18),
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
                                  Text(
                                    'CASE #${claim.id.length >= 4 ? claim.id.substring(0, 4) : claim.id} • ${claim.itemTitle}',
                                    style: t.eyebrow,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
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
                                  Clipboard.setData(
                                      ClipboardData(text: claim.handoverOtp ?? ''));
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
              ),
            if (activeOtpClaims.isNotEmpty) const SizedBox(height: 12),

            // ── TAB VIEW CONTENT ─────────────────────────────────────
            if (_activeSegment == 0)
              _buildPostsContent(context, myPosts, claimsProv, currentUserId)
            else
              _buildClaimsContent(context, myClaims, itemsProv),
          ],
        ),
      ),
    );
  }

  // ── MY POSTS SECTION RENDERER ───────────────────────────────────────
  Widget _buildPostsContent(
    BuildContext context,
    List<ItemModel> posts,
    ClaimsProvider claimsProv,
    String currentUserId,
  ) {
    // 1. Needs action:
    // - incoming claims awaiting finder response (passed_to_finder)
    // - items in handover_pending (ready to verify code)
    final incomingConfirmClaims = claimsProv.claimsByMyItem.values
        .expand((list) => list)
        .where((c) => c.status == 'passed_to_finder')
        .toList();

    final needsActionPosts = posts.where((i) {
      if (i.isHandoverPending) return true;
      final itemClaims = claimsProv.claimsFor(i.id);
      return itemClaims.any((c) => c.isPassedToFinder);
    }).toList();

    // 2. In progress: active, pending_review, claim_pending (waiting for admin or finder)
    final inProgressPosts = posts.where((i) {
      return (i.isActive || i.isPendingReview || i.isClaimPending) &&
          !needsActionPosts.contains(i);
    }).toList();

    // 3. Done: resolved, rejected
    final donePosts = posts.where((i) => i.isResolved || i.isRejected).toList();

    final allEmpty = incomingConfirmClaims.isEmpty &&
        needsActionPosts.isEmpty &&
        inProgressPosts.isEmpty &&
        donePosts.isEmpty;

    if (allEmpty) {
      return _buildAllCaughtUpView(
        title: 'All caught up',
        message: 'You have not posted any lost or found items on campus yet.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Incoming finder confirmations
        if (incomingConfirmClaims.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: SectionPanel(
              title: 'Needs action: Confirm Owner',
              subtitle: 'A finder submitted information matching your lost report',
              icon: CupertinoIcons.exclamationmark_triangle_fill,
              revealIndex: 0,
              child: Column(
                children: [
                  for (final claim in incomingConfirmClaims)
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
          ),

        // Needs Action section (handover pending, enter pickup code)
        if (needsActionPosts.isNotEmpty)
          _buildItemSection(
            context: context,
            title: 'Needs action',
            subtitle: 'Handovers awaiting OTP verification or claim review',
            icon: CupertinoIcons.bell_fill,
            items: needsActionPosts,
            currentUserId: currentUserId,
          ),

        // In progress section
        if (inProgressPosts.isNotEmpty)
          _buildItemSection(
            context: context,
            title: 'In progress',
            subtitle: 'Waiting for verification or claim submissions',
            icon: CupertinoIcons.arrow_2_circlepath,
            items: inProgressPosts,
            currentUserId: currentUserId,
          ),

        // Done section
        if (donePosts.isNotEmpty)
          _buildItemSection(
            context: context,
            title: 'Done',
            subtitle: 'Returned belonging handovers and closed cases',
            icon: CupertinoIcons.checkmark_seal_fill,
            items: donePosts,
            currentUserId: currentUserId,
          ),
      ],
    );
  }

  // ── MY CLAIMS SECTION RENDERER ──────────────────────────────────────
  Widget _buildClaimsContent(
    BuildContext context,
    List<ClaimModel> claims,
    ItemsProvider itemsProv,
  ) {
    // 1. Needs action: handover_pending (enter pickup code / meet finder)
    final needsActionClaims = claims.where((c) => c.status == 'handover_pending' || c.status == 'approved').toList();

    // 2. In progress: awaiting_admin, passed_to_finder
    final inProgressClaims = claims.where((c) => c.status == 'awaiting_admin' || c.status == 'passed_to_finder').toList();

    // 3. Done: resolved, rejected, rejected_fake
    final doneClaims = claims.where((c) => c.status == 'resolved' || c.status == 'rejected' || c.status == 'rejected_fake').toList();

    final allEmpty = needsActionClaims.isEmpty && inProgressClaims.isEmpty && doneClaims.isEmpty;

    if (allEmpty) {
      return _buildAllCaughtUpView(
        title: 'All caught up',
        message: 'You have not submitted any claims on campus items yet.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (needsActionClaims.isNotEmpty)
          _buildClaimSection(
            context: context,
            title: 'Needs action',
            subtitle: 'Approved claims ready for physical pickup verification',
            icon: CupertinoIcons.bell_fill,
            claims: needsActionClaims,
          ),
        if (inProgressClaims.isNotEmpty)
          _buildClaimSection(
            context: context,
            title: 'In progress',
            subtitle: 'Awaiting admin audit or finder review',
            icon: CupertinoIcons.arrow_2_circlepath,
            claims: inProgressClaims,
          ),
        if (doneClaims.isNotEmpty)
          _buildClaimSection(
            context: context,
            title: 'Done',
            subtitle: 'Resolved handovers or closed claims',
            icon: CupertinoIcons.checkmark_seal_fill,
            claims: doneClaims,
          ),
      ],
    );
  }

  Widget _buildItemSection({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required List<ItemModel> items,
    required String currentUserId,
  }) {
    final isDark = context.isDarkMode;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: SectionPanel(
        title: title,
        subtitle: subtitle,
        icon: icon,
        actionLabel: '${items.length}',
        revealIndex: 0,
        child: items.length <= 4
            ? CardCarousel(
                height: 290,
                children: [
                  for (final item in items)
                    CaseCard(
                      item: item,
                      viewerId: currentUserId,
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ItemDetailScreen(itemId: item.id),
                          ),
                        ).then((_) => _reload());
                      },
                    ),
                ],
              )
            : Column(
                children: [
                  for (int i = 0; i < items.length; i++) ...[
                    ListRow(
                      title: items[i].title,
                      subtitle:
                          'Case #${items[i].id.length >= 4 ? items[i].id.substring(0, 4) : items[i].id} • ${items[i].area} • ${DateFormat('MMM d').format(items[i].dateTime)}',
                      icon: items[i].isFound ? CupertinoIcons.checkmark_seal_fill : CupertinoIcons.search,
                      iconBg: items[i].isFound
                          ? (isDark ? AppColors.navyRaised : AppColors.creamRow)
                          : (isDark ? AppColors.navyRaised : AppColors.navy),
                      iconColor: items[i].isFound ? AppColors.hotPink : AppColors.cream,
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ItemDetailScreen(itemId: items[i].id),
                          ),
                        ).then((_) => _reload());
                      },
                    ),
                    if (i < items.length - 1) const SizedBox(height: 8),
                  ],
                ],
              ),
      ),
    );
  }

  Widget _buildClaimSection({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required List<ClaimModel> claims,
  }) {
    final isDark = context.isDarkMode;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: SectionPanel(
        title: title,
        subtitle: subtitle,
        icon: icon,
        actionLabel: '${claims.length}',
        revealIndex: 0,
        child: Column(
          children: [
            for (int i = 0; i < claims.length; i++) ...[
              ListRow(
                title: claims[i].itemTitle,
                subtitle:
                    'Claim #${claims[i].id.length >= 4 ? claims[i].id.substring(0, 4) : claims[i].id} • ${claims[i].status.replaceAll('_', ' ').toUpperCase()}',
                icon: CupertinoIcons.doc_text_fill,
                iconBg: isDark ? AppColors.navyRaised : AppColors.creamRow,
                iconColor: AppColors.hotPink,
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: claims[i].isApproved
                        ? AppColors.hotPink.withValues(alpha: 0.15)
                        : (isDark ? AppColors.navyRaised : AppColors.creamRow),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    claims[i].status.toUpperCase(),
                    style: TextStyle(
                      fontFamily: AppText.monoFamily,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: claims[i].isApproved ? AppColors.hotPink : (isDark ? AppColors.cream : AppColors.navy),
                    ),
                  ),
                ),
                onTap: () {
                  HapticFeedback.lightImpact();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ItemDetailScreen(itemId: claims[i].itemId),
                    ),
                  ).then((_) => _reload());
                },
              ),
              if (i < claims.length - 1) const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAllCaughtUpView({
    required String title,
    required String message,
  }) {
    final t = context.text;
    final isDark = context.isDarkMode;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 48),
      child: Center(
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: isDark ? AppColors.navyRaised : AppColors.creamRow,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                CupertinoIcons.checkmark_alt,
                size: 32,
                color: AppColors.hotPink,
              ),
            ),
            const SizedBox(height: 16),
            Text(title, style: t.h2),
            const SizedBox(height: 6),
            Text(
              message,
              style: t.smallMuted,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
