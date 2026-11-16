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
import '../../core/widgets/section_panel.dart';
import '../../core/widgets/trust_score_badge.dart';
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
                  style: t.captionMint.copyWith(color: Colors.white)),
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
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text('Review Claims (${claims.length})', style: t.h3),
        backgroundColor: Colors.transparent,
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
                  _buildClaimTile(claims[i], i + 1),
              ],
            ),
    );
  }

  Widget _buildClaimTile(ClaimModel claim, int index) {
    final t = context.text;
    final isDark = context.isDarkMode;
    final isApproved = claim.status == 'approved';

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
      subtitle: 'Claimant: ${claim.claimantName}',
      revealIndex: index,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Text('Claimant Trust:', style: t.smallMuted),
                    TrustScoreBadge(score: claim.claimantTrustScore, isCompact: true),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isApproved
                      ? AppColors.hotPink.withValues(alpha: 0.15)
                      : (isDark
                          ? AppColors.navyRaised
                          : AppColors.creamRow),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  claim.status.toUpperCase(),
                  style: isApproved
                      ? t.captionMint.copyWith(color: AppColors.hotPink, fontWeight: FontWeight.bold)
                      : t.captionDim,
                ),
              ),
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
              text: 'Open Handover Verification',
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
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Approve',
                    variant: ButtonVariant.primary,
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      context.read<ClaimsProvider>().approveClaim(claim.id);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: CustomButton(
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
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: CustomButton(
                    text: 'Reject',
                    variant: ButtonVariant.destructive,
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      _showRejectDialog(claim);
                    },
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
