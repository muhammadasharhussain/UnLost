// lib/ui/profile/help_and_about_screen.dart
//
// HELP & ABOUT SCREEN — ORDERED MOBILE SECTIONS:
// 1. Guides: FAQs, About & Credits, Replay Guided Tour
// 2. Demo Switcher: Quick role switches for demo and testing
// 3. Session: Sign out button

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/section_panel.dart';
import '../../features/help/coach_tour.dart';
import '../../providers/auth_provider.dart';
import '../auth/login_screen.dart';
import 'about_credits_screen.dart';
import 'faqs_screen.dart';

class HelpAndAboutScreen extends StatelessWidget {
  const HelpAndAboutScreen({super.key});

  void _showDemoSwitchDialog(BuildContext context) {
    final auth = context.read<AuthProvider>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final p = ctx.palette;
        final t = ctx.text;
        final isDark = ctx.isDarkMode;
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          decoration: BoxDecoration(
            color: isDark ? AppColors.indigoRaised : AppColors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: p.hairline),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: p.hairline,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Switch Demo Account', style: t.h2),
                  const SizedBox(height: 4),
                  Text(
                    'Select a demo account with pre-loaded items and claims.',
                    style: t.smallMuted,
                  ),
                  const SizedBox(height: 16),
                  _buildDemoOption(
                    context: ctx,
                    name: 'Terry Melton (Student)',
                    desc: 'Standard student account with active reports',
                    icon: CupertinoIcons.person_fill,
                    onTap: () async {
                      await auth.login('terry@campus.edu', 'student123');
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (context.mounted) Navigator.pop(context);
                    },
                  ),
                  _buildDemoOption(
                    context: ctx,
                    name: 'Campus Security (Admin)',
                    desc: 'Full administrator review privileges',
                    icon: CupertinoIcons.shield_fill,
                    onTap: () async {
                      await auth.login('admin@campus.edu', 'admin123');
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (context.mounted) Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static Widget _buildDemoOption({
    required BuildContext context,
    required String name,
    required String desc,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final t = context.text;
    final isDark = context.isDarkMode;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? AppColors.navyRaised : AppColors.creamRow,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(icon,
                  size: 20,
                  color: isDark ? AppColors.cream : AppColors.navy),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: t.bodyStrong),
                    Text(desc, style: t.smallMuted),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final t = context.text;
    final p = context.palette;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text('Help & About', style: t.h3),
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
          // ── SECTION 1: GUIDES & SUPPORT ──────────────────────────────
          SectionPanel(
            title: 'Guides & Support',
            icon: CupertinoIcons.book_fill,
            revealIndex: 0,
            child: Column(
              children: [
                _buildRow(
                  title: 'Frequently Asked Questions',
                  subtitle: 'How verification and handovers work',
                  icon: CupertinoIcons.question_circle_fill,
                  context: context,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const FaqsScreen()),
                    );
                  },
                ),
                const SizedBox(height: 10),
                Divider(color: p.hairline, height: 1),
                const SizedBox(height: 10),
                _buildRow(
                  title: 'About UnLost & Credits',
                  subtitle: 'Design team, vision, and mission',
                  icon: CupertinoIcons.info_circle_fill,
                  context: context,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AboutCreditsScreen()),
                    );
                  },
                ),
                const SizedBox(height: 10),
                Divider(color: p.hairline, height: 1),
                const SizedBox(height: 10),
                _buildRow(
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
              ],
            ),
          ),

          // ── SECTION 2: DEMO TOGGLES ──────────────────────────────────
          SectionPanel(
            title: 'Demo & Developer Toggles',
            subtitle: 'Switch accounts for testing purposes',
            icon: CupertinoIcons.slider_horizontal_3,
            revealIndex: 1,
            child: Column(
              children: [
                CustomButton(
                  text: 'Switch Demo Account',
                  variant: ButtonVariant.secondary,
                  onPressed: () => _showDemoSwitchDialog(context),
                ),
              ],
            ),
          ),

          // ── SECTION 3: SESSION ───────────────────────────────────────
          SectionPanel(
            title: 'Session Management',
            icon: CupertinoIcons.square_arrow_left_fill,
            revealIndex: 2,
            child: CustomButton(
              text: 'Sign Out',
              variant: ButtonVariant.danger,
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
          ),
        ],
      ),
    );
  }

  Widget _buildRow({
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
