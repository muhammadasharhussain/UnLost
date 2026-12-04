// lib/ui/claims/claims_review_screen.dart
//
// CLAIMS REVIEW SCREEN — ORDERED MOBILE SECTIONS:
// 1. Guidance: Instructions for comparing claimant proof
// 2. Queue: Claimant verification cards with Approve / Reject / Pass actions

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/constants/categories.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/match_highlight.dart';
import '../../core/widgets/responsive_action_buttons.dart';
import '../../core/widgets/section_panel.dart';
import '../../core/widgets/status_pill.dart';
import '../../core/widgets/trust_score_badge.dart';
import '../../core/utils/status_labels.dart';
import '../../data/models/claim_model.dart';
import '../../providers/claims_provider.dart';
import '../../providers/items_provider.dart';
import '../chat/chat_screen.dart';
import 'handover_screen.dart';

class ClaimsReviewScreen extends StatefulWidget {
  final String itemId;

  const ClaimsReviewScreen({
    super.key,
    required this.itemId,
  });

  @override
  State<ClaimsReviewScreen> createState() => _ClaimsReviewScreenState();
}

class _ClaimsReviewScreenState extends State<ClaimsReviewScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClaimsProvider>().loadClaimsForItem(widget.itemId);
    });
  }

  void _showRejectDialog(ClaimModel claim) {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        final p = ctx.palette;
        final t = ctx.text;
        return AlertDialog(
          backgroundColor: p.panel,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Reject Claim', style: t.h3),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Provide a reason for rejecting this claim:',
                style: t.smallMuted,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: reasonController,
                maxLines: 2,
                style: t.body,
                decoration: InputDecoration(
                  hintText: 'e.g. Details do not match the item',
                  hintStyle: t.smallMuted,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: p.hairline),
                  ),
                ),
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
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              borderRadius: BorderRadius.circular(10),
              onPressed: () {
                final reason = reasonController.text.trim();
                Navigator.pop(ctx);
                context.read<ClaimsProvider>().rejectClaim(
                      claim.id,
                      reason: reason.isEmpty ? 'Proof does not match' : reason,
                    );
              },
              child: Text('Reject',
                  style: t.captionMint.copyWith(color: AppColors.creamSurface)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final claimsProv = context.watch<ClaimsProvider>();
    final claims = claimsProv.claimsFor(widget.itemId);
    final t = context.text;

    return Scaffold(
      appBar: AppBar(
        title: Text('Review Claims (${claims.length})', style: t.h3),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(CupertinoIcons.arrow_left),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: claims.isEmpty
          ? Center(
              child: EmptyStateView(
                title: 'No claims submitted yet',
                message:
                    'When students answer your verification questions, their claims will appear here.',
                icon: CupertinoIcons.doc_text_search,
              ),
            )
          : ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(top: 8, bottom: 24),
              children: [
                // ── SECTION 1: GUIDANCE ─────────────────────────────────────
                SectionPanel(
                  title: 'Ownership Verification',
                  subtitle:
                      'Carefully verify secret answers before approving a handover.',
                  icon: CupertinoIcons.shield_lefthalf_fill,
                  revealIndex: 0,
                  child: Text(
                    'Approving a claim will issue a single-use 6-digit pickup code to the claimant for safe campus exchange.',
                    style: t.smallMuted,
                  ),
                ),

                // ── SECTION 2: CLAIMS QUEUE ─────────────────────────────────
                for (int i = 0; i < claims.length; i++)
                  _buildClaimTile(claims[i], i + 1, claims),
              ],
            ),
    );
  }

  Widget _buildClaimTile(ClaimModel claim, int index, List<ClaimModel> allClaims) {
    final t = context.text;
    final p = context.palette;
    final isApproved =
        claim.status == 'approved' || claim.status == 'handover_pending';
    final isResolved = claim.status == 'resolved';
    final hasAnyApproved = allClaims.any((c) =>
        c.status == 'approved' ||
        c.status == 'handover_pending' ||
        c.status == 'resolved');
    final isClosedOther = !isApproved &&
        !isResolved &&
        (hasAnyApproved ||
            (claim.isRejected &&
                (claim.rejectionReason
                        ?.toLowerCase()
                        .contains('another claim was approved') ??
                    false)));
    final isRejected = !isClosedOther && (claim.isRejected || claim.isRejectedFake);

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

    final statusKey = isApproved
        ? 'approved'
        : (isClosedOther ? 'closed_other_approved' : claim.status);

    return SectionPanel(
      title: claimCardTitle(claim.claimantName),
      subtitle: 'Verification review',
      revealIndex: index,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Text('Claimant Trust:', style: t.smallMuted),
              TrustScoreBadge(score: claim.claimantTrustScore, isCompact: true),
              StatusPill(status: statusKey, isCompact: true),
            ],
          ),
          const SizedBox(height: 14),

          // Answer comparison widget for Finder
          ClaimVerificationComparison(
            questions: questions,
            finderAnswers: finderAnswers,
            claimantAnswers: claim.answers,
            category: category,
            isClaimant: false,
          ),

          const SizedBox(height: 14),
          if (isApproved) ...[
            CustomButton(
              text: 'Enter pickup code',
              icon: CupertinoIcons.lock_shield,
              variant: ButtonVariant.primary,
              onPressed: () {
                HapticFeedback.lightImpact();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => HandoverScreen(claimId: claim.id),
                  ),
                );
              },
            ),
          ] else if (isResolved) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.successChipBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.successInk),
              ),
              child: Text(
                'Returned — handover completed.',
                style: t.smallStrong.copyWith(color: p.successInk),
              ),
            ),
          ] else if (isClosedOther) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.rowBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.hairline),
              ),
              child: Text(
                'Closed: another claim was approved',
                style: t.smallMuted,
              ),
            ),
          ] else if (isRejected) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.errorChipBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.errorInk),
              ),
              child: Text(
                claim.rejectionReason ?? 'Rejected',
                style: t.smallStrong.copyWith(color: p.errorInk),
              ),
            ),
          ] else ...[
            ResponsiveActionButtons(
              buttons: [
                ActionButtonSpec(
                  text: 'Approve',
                  variant: ButtonVariant.primary,
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    context.read<ClaimsProvider>().approveClaim(claim.id);
                  },
                ),
                ActionButtonSpec(
                  text: 'Chat',
                  variant: ButtonVariant.secondary,
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatScreen(
                          claimId: claim.id,
                          recipientName: claim.claimantName,
                        ),
                      ),
                    );
                  },
                ),
                ActionButtonSpec(
                  text: 'Reject',
                  variant: ButtonVariant.destructive,
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    _showRejectDialog(claim);
                  },
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
