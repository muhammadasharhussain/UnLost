// lib/ui/profile/profile_screen.dart
//
// PROFILE SCREEN — ORDERED MOBILE SECTIONS:
// 1. Identity & Trust: Student name, email, phone, role and TrustScoreBadge
// 2. Feedback Received: Handover reviews received by user
// 3. Settings: Dark mode toggle & notification preferences
// 4. Help & About: FAQs, About & Credits, and Replay Tour

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/section_panel.dart';
import '../../core/widgets/trust_score_badge.dart';
import '../../features/help/coach_tour.dart';
import '../../features/reviews/reviews_widgets.dart';
import '../../providers/auth_provider.dart';
import '../../providers/reviews_provider.dart';
import '../auth/login_screen.dart';
import 'help_and_about_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    final t = context.text;
    final p = context.palette;

    if (user == null) {
      return Center(
        child: CustomButton(
          text: 'Sign In',
          variant: ButtonVariant.primary,
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
            );
          },
        ),
      );
    }

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(top: 8, bottom: 96),
      children: [
        // ── SECTION 1: IDENTITY & TRUST ─────────────────────────────────
        SectionPanel(
          title: 'Identity & Campus Trust',
          subtitle: 'Verified campus credentials',
          icon: CupertinoIcons.person_badge_plus_fill,
          revealIndex: 0,
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor:
                        isDark ? AppColors.navyRaised : AppColors.creamRow,
                    child: Text(
                      user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                      style: t.h2.copyWith(
                        color: isDark ? AppColors.hotPink : AppColors.navy,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.name, style: t.h3),
                        Text(user.email, style: t.smallMuted),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: user.isAdmin
                                    ? AppColors.hotPink.withValues(alpha: 0.2)
                                    : (isDark
                                        ? AppColors.navyRaised
                                        : AppColors.creamRow),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                user.isAdmin ? 'CAMPUS ADMIN' : 'STUDENT',
                                style: user.isAdmin
                                    ? t.captionDim.copyWith(
                                        color: AppColors.hotPink,
                                        fontWeight: FontWeight.w700,
                                      )
                                    : t.captionDim.copyWith(
                                        color: p.text,
                                        fontWeight: FontWeight.w600,
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  TrustScoreBadge(score: user.trustScore),
                ],
              ),
              const SizedBox(height: 14),
              Divider(color: p.hairline, height: 1),
              const SizedBox(height: 12),
              _buildInfoRow(
                  label: 'Campus Phone',
                  value: user.phone.isNotEmpty ? user.phone : 'Not set',
                  context: context),
              const SizedBox(height: 8),
              _buildInfoRow(
                  label: 'Account Role',
                  value: user.role.toUpperCase(),
                  context: context),
            ],
          ),
        ),

        // ── SECTION 2: FEEDBACK RECEIVED ────────────────────────────────
        SectionPanel(
          title: 'Feedback Received',
          subtitle: 'Community handover endorsements',
          icon: CupertinoIcons.star_fill,
          revealIndex: 1,
          child: Consumer<ReviewsProvider>(
            builder: (context, reviewsProv, _) {
              final reviews = reviewsProv.reviewsFor(user.id);
              if (reviews.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'No handover reviews received yet.',
                    style: t.bodyMuted,
                  ),
                );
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

        // ── SECTION 3: SETTINGS ─────────────────────────────────────────
        SectionPanel(
          title: 'Settings',
          icon: CupertinoIcons.gear_alt_fill,
          revealIndex: 2,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        isDark ? CupertinoIcons.moon_fill : CupertinoIcons.sun_max_fill,
                        size: 18,
                        color: isDark ? AppColors.cream : AppColors.navy,
                      ),
                      const SizedBox(width: 10),
                      Text('Dark Theme', style: t.body),
                    ],
                  ),
                  CupertinoSwitch(
                    value: isDark,
                    activeTrackColor: AppColors.hotPink,
                    onChanged: (val) {
                      HapticFeedback.selectionClick();
                      context.read<ThemeProvider>().toggleTheme();
                    },
                  ),
                ],
              ),
            ],
          ),
        ),

        // ── SECTION 4: HELP AND ABOUT ───────────────────────────────────
        SectionPanel(
          title: 'Help & About',
          icon: CupertinoIcons.question_circle_fill,
          revealIndex: 3,
          child: Column(
            children: [
              _buildNavigationRow(
                title: 'Help Center & Demo Accounts',
                subtitle: 'FAQs, credits, and account switchers',
                icon: CupertinoIcons.book_fill,
                context: context,
                onTap: () {
                  HapticFeedback.lightImpact();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const HelpAndAboutScreen()),
                  );
                },
              ),
              const SizedBox(height: 10),
              Divider(color: p.hairline, height: 1),
              const SizedBox(height: 10),
              _buildNavigationRow(
                title: 'Replay Guided Tour',
                subtitle: 'Walk through key app features again',
                icon: CupertinoIcons.arrow_counterclockwise_circle_fill,
                context: context,
                onTap: () {
                  HapticFeedback.lightImpact();
                  TourController.resetTour();
                  TourController.start(context);
                },
              ),
              const SizedBox(height: 14),
              CustomButton(
                text: 'Sign Out',
                variant: ButtonVariant.secondary,
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  auth.logout();
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow({
    required String label,
    required String value,
    required BuildContext context,
  }) {
    final t = context.text;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: t.smallMuted),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: t.bodyStrong,
            textAlign: TextAlign.end,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildNavigationRow({
    required String title,
    required String subtitle,
    required IconData icon,
    required BuildContext context,
    required VoidCallback onTap,
  }) {
    final t = context.text;
    final p = context.palette;
    final isDark = context.isDarkMode;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: isDark ? AppColors.cream : AppColors.navy,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: t.bodyStrong),
                  Text(subtitle, style: t.smallMuted),
                ],
              ),
            ),
            Icon(CupertinoIcons.chevron_right, size: 14, color: p.textDim),
          ],
        ),
      ),
    );
  }
}
