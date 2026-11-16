// lib/ui/items/item_detail_screen.dart
//
// ITEM DETAIL SCREEN — ORDERED MOBILE SECTIONS:
// 1. Summary: Title, Found/Lost pill, category chip, high-value badge, description
// 2. Progress: "You are here" stages with "?" explainer sheet
// 3. Details: Location, date/time, poster trust badge, and private answers (owner-only)
// 4. Feedback: Reviews and community trust
// Primary action is a sticky bottom button above the bottom tab bar.

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/case_progress_logic.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/case_progress.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/section_panel.dart';
import '../../core/widgets/status_pill.dart';
import '../../core/widgets/trust_score_badge.dart';
import '../../data/models/claim_model.dart';
import '../../data/models/item_model.dart';
import '../../features/reviews/reviews_widgets.dart';
import '../../providers/auth_provider.dart';
import '../../providers/claims_provider.dart';
import '../../providers/items_provider.dart';
import '../../providers/reviews_provider.dart';
import '../../core/constants/categories.dart';
import '../../core/widgets/match_highlight.dart';
import '../claims/claim_form_screen.dart';
import '../claims/claims_review_screen.dart';
import '../claims/finder_claim_screen.dart';
import '../claims/handover_screen.dart';
import '../../features/reviews/review_sheet.dart';

class ItemDetailScreen extends StatefulWidget {
  final String itemId;

  const ItemDetailScreen({
    super.key,
    required this.itemId,
  });

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  ItemModel? _item;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadItem();
  }

  Future<void> _loadItem({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final itemsProv = context.read<ItemsProvider>();
      final item = await itemsProv.getItemById(widget.itemId);
      if (!mounted) return;

      setState(() {
        _item = item;
        _isLoading = false;
      });
      if (mounted) {
        await context.read<ClaimsProvider>().loadClaimsForItem(item.id);
        if (mounted) {
          await context.read<ReviewsProvider>().loadForUser(item.posterId);
        }
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final p = context.palette;
    final t = context.text;
    final auth = context.watch<AuthProvider>();
    final claimsProv = context.watch<ClaimsProvider>();
    final user = auth.currentUser;
    final userId = user?.id ?? '';
    final isAdmin = user?.isAdmin == true;

    final item = _item;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Item Details'),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: const Center(
          child: CupertinoActivityIndicator(color: AppColors.mint),
        ),
      );
    }

    if (item == null || _error != null) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Item Details'),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: Center(
          child: Text(_error ?? 'Item not found', style: t.body),
        ),
      );
    }

    final claims = claimsProv.claimsFor(item.id);
    final myClaim = claimsProv.myClaimOn(item.id);
    final progress = progressFor(
      item: item,
      claims: claims,
      claimContext: myClaim,
      viewerId: userId,
      viewerIsAdmin: isAdmin,
    );

    final isOwner = item.posterId == userId;
    final canClaim = !isOwner && !isAdmin && myClaim == null && !item.isResolved;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(item.title, style: t.h3),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(CupertinoIcons.arrow_left),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.creamSurface,
            border: Border(top: BorderSide(color: p.hairline)),
          ),
          child: _buildStickyActionButton(context, item, canClaim, isOwner, myClaim),
        ),
      ),
      body: RefreshIndicator(
        color: AppColors.hotPink,
        onRefresh: () async {
          HapticFeedback.lightImpact();
          await _loadItem(silent: true);
        },
        child: ListView(
          physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics()),
          padding: const EdgeInsets.only(top: 8, bottom: 24),
          children: [
            // ── SECTION 1: SUMMARY ──────────────────────────────────────
            SectionPanel(
              title: item.title,
              revealIndex: 0,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      StatusPill(status: item.status),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.navyRaised
                              : AppColors.creamRow,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          item.category.toUpperCase(),
                          style: t.captionDim,
                        ),
                      ),
                      if (item.isHighValue) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.navyRaised
                                : AppColors.creamRow,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'HIGH VALUE',
                            style: TextStyle(
                              fontFamily: AppText.monoFamily,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.hotPink,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    item.description,
                    style: t.body,
                  ),
                ],
              ),
            ),

            // ── SECTION 2: PROGRESS (You Are Here) ───────────────────────
            SectionPanel(
              title: 'Verification Progress',
              subtitle: 'Current status: ${progress.statusText}',
              icon: CupertinoIcons.chart_bar_alt_fill,
              revealIndex: 1,
              child: CaseProgressView(
                item: item,
                progress: progress,
              ),
            ),

            // ── SECTION 3: DETAILS ──────────────────────────────────────
            SectionPanel(
              title: 'Details & Campus Location',
              icon: CupertinoIcons.info_circle_fill,
              revealIndex: 2,
              child: Column(
                children: [
                  _buildDetailRow(
                    label: 'Campus Area',
                    value: item.area,
                    icon: CupertinoIcons.location_solid,
                  ),
                  const SizedBox(height: 10),
                  _buildDetailRow(
                    label: 'Date & Time',
                    value: DateFormat('MMMM d, yyyy • h:mm a')
                        .format(item.dateTime),
                    icon: CupertinoIcons.calendar,
                  ),
                  const SizedBox(height: 10),
                  _buildPostedByRow(
                    label: 'Posted by',
                    posterName: item.posterName,
                    trustScore: item.posterTrustScore,
                    icon: CupertinoIcons.person_fill,
                  ),
                ],
              ),
            ),

            // ── SECTION 4: MY SUBMITTED PROOF (CLAIMANT ONLY) ───────────
            if (myClaim != null)
              SectionPanel(
                title: 'Your Submitted Claim',
                subtitle: 'Status: ${myClaim.status.toUpperCase()}',
                icon: CupertinoIcons.doc_text_fill,
                revealIndex: 3,
                child: ClaimVerificationComparison(
                  questions: [
                    AppCategories.getVerificationQuestion1(item.category),
                    AppCategories.getVerificationQuestion2(item.category),
                  ],
                  finderAnswers: const [], // strictly omitted for claimant
                  claimantAnswers: myClaim.answers,
                  category: item.category,
                  isClaimant: true,
                ),
              ),

            // ── SECTION 5: FEEDBACK / REVIEWS ───────────────────────────
            SectionPanel(
              title: 'Poster Trust & Feedback',
              subtitle: 'Campus handover reviews for ${item.posterName}',
              icon: CupertinoIcons.star_fill,
              revealIndex: 4,
              child: Consumer<ReviewsProvider>(
                builder: (context, revProv, _) {
                  final reviews = revProv.reviewsFor(item.posterId);
                  if (reviews.isEmpty) {
                    return Text('No previous reviews for this student',
                        style: t.smallMuted);
                  }
                  return Column(
                    children: [
                      for (final r in reviews.take(3))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: ReviewTile(review: r),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStickyActionButton(
    BuildContext context,
    ItemModel item,
    bool canClaim,
    bool isOwner,
    ClaimModel? myClaim,
  ) {
    final claims = context.read<ClaimsProvider>().claimsFor(item.id);
    final isResolved = item.isResolved;

    if (canClaim) {
      return CustomButton(
        text: item.isFound ? 'Claim this item' : 'I found this item',
        variant: ButtonVariant.primary,
        onPressed: () {
          HapticFeedback.mediumImpact();
          if (item.isFound) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ClaimFormScreen(item: item),
              ),
            ).then((_) => _loadItem(silent: true));
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => FinderClaimScreen(item: item),
              ),
            ).then((_) => _loadItem(silent: true));
          }
        },
      );
    }

    if (isOwner && claims.isNotEmpty) {
      return CustomButton(
        text: 'Review ${claims.length} Claim(s)',
        variant: ButtonVariant.primary,
        onPressed: () {
          HapticFeedback.lightImpact();
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ClaimsReviewScreen(itemId: item.id),
            ),
          ).then((_) => _loadItem(silent: true));
        },
      );
    }

    if (myClaim != null) {
      if (myClaim.isApproved && !isResolved) {
        return CustomButton(
          text: 'View Pickup Code (${myClaim.handoverOtp ?? "Ready"})',
          variant: ButtonVariant.primary,
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => HandoverScreen(claimId: myClaim.id),
              ),
            ).then((_) => _loadItem(silent: true));
          },
        );
      }
      return CustomButton(
        text: 'View Your Claim (${myClaim.status.toUpperCase()})',
        variant: ButtonVariant.secondary,
        onPressed: () {
          HapticFeedback.lightImpact();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Your claim is currently: ${myClaim.status}'),
              duration: const Duration(seconds: 2),
            ),
          );
        },
      );
    }

    if (isResolved) {
      return CustomButton(
        text: 'Leave Feedback & Review',
        variant: ButtonVariant.primary,
        onPressed: () {
          HapticFeedback.lightImpact();
          ReviewSheet.show(
            context,
            caseId: item.id,
            viewerId: item.posterId,
            aboutUserId: item.posterId,
            aboutName: item.posterName,
          );
        },
      );
    }

    // If viewing own item with no claims, or general viewer where no action applies
    return const SizedBox.shrink();
  }

  Widget _buildDetailRow({
    required String label,
    required String value,
    required IconData icon,
    Widget? trailing,
  }) {
    final t = context.text;
    final p = context.palette;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: p.textDim),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: t.smallMuted),
              Text(value, style: t.bodyStrong),
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          trailing,
        ],
      ],
    );
  }

  Widget _buildPostedByRow({
    required String label,
    required String posterName,
    required int trustScore,
    required IconData icon,
  }) {
    final t = context.text;
    final p = context.palette;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: p.textDim),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: t.smallMuted),
              const SizedBox(height: 2),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  Text(posterName, style: t.bodyStrong),
                  TrustScoreBadge(score: trustScore, isCompact: true),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
