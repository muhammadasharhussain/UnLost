// lib/ui/admin/admin_dashboard_screen.dart
//
// ADMIN DASHBOARD SCREEN — ORDERED MOBILE SECTIONS:
// Segmented control under app bar: Posts / Claims / Feedback
// Stack of sections with review cards and Approve / Reject / Pass in card footer.

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/categories.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/match_highlight.dart';
import '../../core/widgets/section_panel.dart';
import '../../core/widgets/trust_score_badge.dart';
import '../../data/models/claim_model.dart';
import '../../data/models/item_model.dart';
import '../../providers/admin_provider.dart';
import '../../providers/items_provider.dart';
import '../../providers/reviews_provider.dart';

class AdminDashboardScreen extends StatefulWidget {
  final bool isEmbedded;

  const AdminDashboardScreen({
    super.key,
    this.isEmbedded = false,
  });

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _activeQueue = 0; // 0 = Posts, 1 = Claims, 2 = Feedback

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().loadAdminData();
      context.read<ReviewsProvider>().loadAll();
    });
  }

  void _showRejectPostDialog(ItemModel item) {
    String selectedReason = AppConstants.postRejectionReasons.first;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          final p = context.palette;
          final t = context.text;
          return AlertDialog(
            backgroundColor: p.panel,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text('Reject Post', style: t.h3),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Select reason for rejecting "${item.title}":',
                    style: t.smallMuted),
                const SizedBox(height: 12),
                for (final reason in AppConstants.postRejectionReasons)
                  RadioListTile<String>(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(reason, style: t.body),
                    value: reason,
                    groupValue: selectedReason,
                    activeColor: AppColors.mint,
                    onChanged: (val) {
                      setDialogState(() => selectedReason = val!);
                    },
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text('Cancel', style: t.bodyMuted),
              ),
              CupertinoButton(
                color: AppColors.error,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                borderRadius: BorderRadius.circular(10),
                onPressed: () {
                  Navigator.pop(ctx);
                  context
                      .read<AdminProvider>()
                      .rejectPost(item.id, selectedReason);
                },
                child: Text('Reject',
                    style: t.captionMint.copyWith(color: Colors.white)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showRejectClaimDialog(ClaimModel claim) {
    String selectedReason = AppConstants.claimRejectionReasons.first;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          final p = context.palette;
          final t = context.text;
          return AlertDialog(
            backgroundColor: p.panel,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text('Reject Claim', style: t.h3),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Select reason for rejecting this claim:',
                    style: t.smallMuted),
                const SizedBox(height: 12),
                for (final reason in AppConstants.claimRejectionReasons)
                  RadioListTile<String>(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(reason, style: t.body),
                    value: reason,
                    groupValue: selectedReason,
                    activeColor: AppColors.mint,
                    onChanged: (val) {
                      setDialogState(() => selectedReason = val!);
                    },
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text('Cancel', style: t.bodyMuted),
              ),
              CupertinoButton(
                color: AppColors.error,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                borderRadius: BorderRadius.circular(10),
                onPressed: () {
                  Navigator.pop(ctx);
                  context
                      .read<AdminProvider>()
                      .rejectClaim(claim.id, selectedReason);
                },
                child: Text('Reject',
                    style: t.captionMint.copyWith(color: Colors.white)),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final reviews = context.watch<ReviewsProvider>();
    final isDark = context.isDarkMode;
    final t = context.text;
    final p = context.palette;

    final pendingPosts = admin.pendingPosts;
    final pendingClaims = admin.pendingClaims;
    final allFeedback = reviews.reunions;

    final Widget body = RefreshIndicator(
      color: AppColors.hotPink,
      backgroundColor: isDark ? AppColors.navyRaised : AppColors.creamSurface,
      onRefresh: () async {
        HapticFeedback.lightImpact();
        await Future.wait([
          admin.loadAdminData(),
          reviews.loadAll(),
        ]);
      },
      child: ListView(
        physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics()),
        padding: const EdgeInsets.only(top: 8, bottom: 96),
        children: [
          // Segmented Control (Posts / Claims / Feedback)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              height: 42,
              decoration: BoxDecoration(
                color: isDark ? AppColors.navyRaised : AppColors.creamRow,
                borderRadius: BorderRadius.circular(21),
                border: Border.all(color: p.hairline),
              ),
              child: Row(
                children: [
                  _buildQueueTab(
                    label: 'Posts',
                    count: pendingPosts.length,
                    index: 0,
                  ),
                  _buildQueueTab(
                    label: 'Claims',
                    count: pendingClaims.length,
                    index: 1,
                  ),
                  _buildQueueTab(
                    label: 'Feedback',
                    count: allFeedback.length,
                    index: 2,
                  ),
                ],
              ),
            ),
          ),

          // ── POSTS QUEUE ──────────────────────────────────────────────
          if (_activeQueue == 0) ...[
            if (pendingPosts.isEmpty)
              Padding(
                padding: const EdgeInsets.all(32),
                child: EmptyStateView(
                  title: 'All posts verified',
                  message: 'No pending posts awaiting campus admin approval.',
                  icon: CupertinoIcons.checkmark_shield_fill,
                ),
              )
            else
              for (int i = 0; i < pendingPosts.length; i++)
                _buildPostReviewSection(pendingPosts[i], i),
          ],

          // ── CLAIMS QUEUE ─────────────────────────────────────────────
          if (_activeQueue == 1) ...[
            if (pendingClaims.isEmpty)
              Padding(
                padding: const EdgeInsets.all(32),
                child: EmptyStateView(
                  title: 'All claims reviewed',
                  message: 'No pending ownership claims awaiting admin review.',
                  icon: CupertinoIcons.checkmark_seal_fill,
                ),
              )
            else
              for (int i = 0; i < pendingClaims.length; i++)
                _buildClaimReviewSection(pendingClaims[i], i),
          ],

          // ── FEEDBACK QUEUE ───────────────────────────────────────────
          if (_activeQueue == 2) ...[
            if (allFeedback.isEmpty)
              Padding(
                padding: const EdgeInsets.all(32),
                child: EmptyStateView(
                  title: 'No feedback yet',
                  message: 'Completed handovers will show community feedback here.',
                  icon: CupertinoIcons.star_lefthalf_fill,
                ),
              )
            else
              SectionPanel(
                title: 'Campus Handover Reviews',
                subtitle: 'Audited user feedback ratings',
                revealIndex: 0,
                child: Column(
                  children: [
                    for (final r in allFeedback)
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.indigoDeep
                              : AppColors.lavenderSoft,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: p.hairline),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text(r.itemTitle, style: t.bodyStrong),
                                Row(
                                  children: [
                                    const Icon(CupertinoIcons.star_fill,
                                        size: 14, color: AppColors.mint),
                                    const SizedBox(width: 4),
                                    Text('${r.rating}.0', style: t.bodyStrong),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(r.comment, style: t.smallMuted),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );

    if (widget.isEmbedded) {
      return body;
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text('Admin Dashboard', style: t.h3),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: body,
    );
  }

  Widget _buildQueueTab({
    required String label,
    required int count,
    required int index,
  }) {
    final isSelected = _activeQueue == index;
    final t = context.text;
    final p = context.palette;
    final isDark = context.isDarkMode;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _activeQueue = index);
        },
        child: Container(
          decoration: BoxDecoration(
            color: isSelected
                ? (isDark ? AppColors.creamSurface : AppColors.navy)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Center(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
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
                  if (count > 0) ...[
                    const SizedBox(width: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.hotPink
                            : (isDark
                                ? AppColors.navy
                                : AppColors.creamSurface),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$count',
                        style: t.captionDim.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isSelected
                              ? AppColors.onPink
                              : p.text,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPostReviewSection(ItemModel item, int index) {
    final t = context.text;
    final admin = context.read<AdminProvider>();

    return SectionPanel(
      title: item.title,
      subtitle: '${item.category.toUpperCase()} • ${item.campusArea}',
      revealIndex: index,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item.description, style: t.body),
          const SizedBox(height: 10),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text('Poster Trust:', style: t.smallMuted),
              TrustScoreBadge(score: item.userTrustScore, isCompact: true),
            ],
          ),
          const SizedBox(height: 14),
          // Footer actions: Approve / Reject / Pass
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  text: 'Approve',
                  variant: ButtonVariant.primary,
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    admin.approvePost(item.id);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: CustomButton(
                  text: 'Reject',
                  variant: ButtonVariant.destructive,
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    _showRejectPostDialog(item);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildClaimReviewSection(ClaimModel claim, int index) {
    final t = context.text;
    final admin = context.read<AdminProvider>();

    final item = context
        .watch<ItemsProvider>()
        .items
        .where((i) => i.id == claim.itemId)
        .firstOrNull;
    final category = item?.category ?? claim.itemCategory;
    final questions = [
      AppCategories.getVerificationQuestion1(category),
      AppCategories.getVerificationQuestion2(category),
    ];
    final finderAnswers = item?.hiddenFields.isNotEmpty == true
        ? item!.hiddenFields
        : claim.finderAnswers;

    return SectionPanel(
      title: 'Claim #${claim.id.length >= 4 ? claim.id.substring(0, 4) : claim.id}',
      subtitle: 'Claim on item "${claim.itemTitle}"',
      revealIndex: index,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text('Claimant: ${claim.claimantName}', style: t.bodyStrong),
              TrustScoreBadge(score: claim.claimantTrustScore, isCompact: true),
            ],
          ),
          const SizedBox(height: 12),

          // Admin comparison view
          ClaimVerificationComparison(
            questions: questions,
            finderAnswers: finderAnswers,
            claimantAnswers: claim.answers,
            category: category,
            isClaimant: false,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  text: 'Pass to Finder',
                  variant: ButtonVariant.primary,
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    admin.passClaim(claim.id);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: CustomButton(
                  text: 'Reject',
                  variant: ButtonVariant.destructive,
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    _showRejectClaimDialog(claim);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
