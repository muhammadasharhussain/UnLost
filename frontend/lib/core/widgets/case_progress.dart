// lib/core/widgets/case_progress.dart
import 'package:flutter/material.dart' hide StepState;
import '../case_progress_logic.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class CaseProgressView extends StatefulWidget {
  final CaseProgress progress;
  final dynamic item;
  final bool compact;
  final bool? onDarkSurface;

  const CaseProgressView({
    super.key,
    required this.progress,
    this.item,
    this.compact = false,
    this.onDarkSurface,
  });

  @override
  State<CaseProgressView> createState() => _CaseProgressViewState();
}

class _CaseProgressViewState extends State<CaseProgressView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.65, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _showHowItWorksSheet(BuildContext context, UnlostPalette p, bool dark) {
    final stages = [
      (
        title: 'Posted',
        desc: 'Item submitted to UnLost with description and location.',
        icon: Icons.post_add_rounded,
        matchLabels: ['POSTED', 'SUBMITTED', 'MESSAGE', 'SENT'],
      ),
      (
        title: 'Admin review',
        desc: 'Admin checks the post is genuine and protects against spam.',
        icon: Icons.admin_panel_settings_rounded,
        matchLabels: ['REVIEW', 'QUEUE', 'ADMIN OK'],
      ),
      (
        title: 'Claim or Found',
        desc: 'A student files a claim with answers, or finder reports a match.',
        icon: Icons.search_rounded,
        matchLabels: ['OPEN', 'CLAIM', 'FOUND HIT', 'CLAIMS'],
      ),
      (
        title: 'Admin verifies answers',
        desc: 'Admin verifies the private answers against stored details.',
        icon: Icons.verified_user_rounded,
        matchLabels: ['ADMIN', 'ADMIN REVIEW'],
      ),
      (
        title: 'Owner/finder confirms',
        desc: 'Owner or finder confirms the claimant and coordinates.',
        icon: Icons.handshake_rounded,
        matchLabels: ['FINDER', 'OWNER', 'CONFIRMED', 'APPROVED', 'POST OK'],
      ),
      (
        title: 'Handover (pickup code)',
        desc: 'Parties meet publicly; claimant reads secret 6-digit code.',
        icon: Icons.pin_rounded,
        matchLabels: ['HANDOVER', 'OTP CODE'],
      ),
      (
        title: 'Returned',
        desc: 'Item safely returned to rightful owner. Case closed!',
        icon: Icons.celebration_rounded,
        matchLabels: ['RETURNED', 'RESOLVE'],
      ),
    ];

    final currentStep = widget.progress.steps.firstWhere(
      (s) => s.state == StepState.current,
      orElse: () => widget.progress.steps.last,
    );
    final currentLabel = currentStep.label.toUpperCase();

    int activeStageIndex = 0;
    for (int i = 0; i < stages.length; i++) {
      if (stages[i].matchLabels.any((l) => currentLabel.contains(l))) {
        activeStageIndex = i;
        break;
      }
    }
    if (widget.progress.steps.every((s) => s.state == StepState.done)) {
      activeStageIndex = stages.length - 1;
    }

    final cardBg = dark ? AppColors.darkCard : AppColors.creamSurface;
    final border = dark ? AppColors.darkBorder : AppColors.creamBorder;
    final stageAccent = dark ? AppColors.hotPink : AppColors.pinkInk;
    final t = AppText(p);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.82,
          ),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: border, width: 1.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.textFaint.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: stageAccent.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.help_outline_rounded,
                        color: stageAccent,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('How it works', style: t.h3),
                          const SizedBox(height: 4),
                          Text(
                            '7 VERIFICATION STAGES',
                            style: t.eyebrow,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close_rounded, color: p.textDim, size: 20),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
              ),
              const Divider(height: 24),
              Flexible(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  shrinkWrap: true,
                  itemCount: stages.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 8),
                  itemBuilder: (context, idx) {
                    final item = stages[idx];
                    final isHere = idx == activeStageIndex;
                    final isDone = idx < activeStageIndex;

                    final itemBorderColor = isHere
                        ? stageAccent
                        : (isDone ? border : border.withValues(alpha: 0.5));

                    final itemBg = isHere
                        ? stageAccent.withValues(alpha: dark ? 0.12 : 0.08)
                        : (dark ? AppColors.darkSurface : AppColors.lightSurface);

                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: itemBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: itemBorderColor,
                          width: isHere ? 1.5 : 1.0,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isHere
                                  ? stageAccent
                                  : (isDone
                                      ? stageAccent.withValues(alpha: 0.2)
                                      : border.withValues(alpha: 0.3)),
                            ),
                            child: Icon(
                              item.icon,
                              size: 18,
                              color: isHere
                                  ? (dark ? AppColors.onPink : AppColors.cream)
                                  : (isDone ? stageAccent : p.textFaint),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      '${idx + 1}. ${item.title}',
                                      style: t.smallStrong.copyWith(
                                        color: isHere ? stageAccent : p.text,
                                      ),
                                    ),
                                    if (isHere)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: (dark
                                                  ? AppColors.hotPink
                                                  : AppColors.pinkInk)
                                              .withValues(
                                                  alpha: dark ? 0.25 : 0.18),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          'YOU ARE HERE',
                                          style: t.eyebrowPink,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  item.desc,
                                  style: t.smallMuted,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final dark = widget.onDarkSurface ?? p.isDark;
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    final doneColor = dark ? AppColors.pinkOnDark : AppColors.pinkInk;
    final currentColor = dark ? AppColors.cream : AppColors.navy;
    final pendingColor = dark ? AppColors.darkBorder : AppColors.creamBorder;
    final errorColor = dark ? AppColors.errorInkDark : AppColors.errorInkLight;
    final statusMutedColor = dark ? AppColors.mutedLight : AppColors.muted;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: widget.progress.steps.map((step) {
            Color segColor;
            String stateDesc;
            switch (step.state) {
              case StepState.done:
                segColor = doneColor;
                stateDesc = 'completed';
                break;
              case StepState.current:
                segColor = currentColor;
                stateDesc = 'current stage (you are here)';
                break;
              case StepState.rejected:
                segColor = errorColor;
                stateDesc = 'rejected';
                break;
              case StepState.pending:
                segColor = pendingColor;
                stateDesc = 'pending';
                break;
            }

            final isCurrent = step.state == StepState.current && !reduceMotion;

            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2.0),
                child: Tooltip(
                  message: '${step.label}: $stateDesc',
                  child: Semantics(
                    label: 'Stage ${step.label}: $stateDesc',
                    child: isCurrent
                        ? AnimatedBuilder(
                            animation: _pulseAnimation,
                            builder: (context, _) => Container(
                              height: 3.5,
                              decoration: BoxDecoration(
                                color: segColor.withValues(
                                  alpha: _pulseAnimation.value,
                                ),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          )
                        : Container(
                            height: 3.5,
                            decoration: BoxDecoration(
                              color: segColor,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                widget.progress.statusText,
                style: t.smallMuted.copyWith(
                  color: widget.progress.isRejected
                      ? errorColor
                      : statusMutedColor,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Semantics(
              button: true,
              label: 'How it works: explanation of case stages',
              child: InkWell(
                onTap: () => _showHowItWorksSheet(context, p, dark),
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.all(2.0),
                  child: Icon(
                    Icons.help_outline_rounded,
                    size: 16,
                    color: doneColor,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
