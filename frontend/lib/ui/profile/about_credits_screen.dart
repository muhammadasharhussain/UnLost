// lib/ui/profile/about_credits_screen.dart
//
// ABOUT & CREDITS SCREEN — ORDERED MOBILE SECTIONS:
// 1. Mission: App wordmark and purpose
// 2. Credits: Design and engineering team members

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/section_panel.dart';
import '../../core/widgets/unlost_wordmark.dart';

class AboutCreditsScreen extends StatelessWidget {
  const AboutCreditsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.text;
    final isDark = context.isDarkMode;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text('About & Credits', style: t.h3),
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
          // ── SECTION 1: MISSION & BRAND ───────────────────────────────
          SectionPanel(
            title: '',
            revealIndex: 0,
            child: Column(
              children: [
                const SizedBox(height: 8),
                const Center(
                  child: UnlostWordmark(
                    fontSize: 32,
                    showIcon: true,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  AppConstants.appTagline,
                  textAlign: TextAlign.center,
                  style: t.bodyStrong,
                ),
                const SizedBox(height: 8),
                Text(
                  AppConstants.aboutDescription,
                  textAlign: TextAlign.center,
                  style: t.smallMuted,
                ),
              ],
            ),
          ),

          // ── SECTION 2: CREDITS ───────────────────────────────────────
          SectionPanel(
            title: 'Design & Engineering Team',
            subtitle: 'Crafted for campus communities',
            icon: CupertinoIcons.sparkles,
            revealIndex: 1,
            child: Column(
              children: [
                for (final name in AppConstants.teamCredits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: isDark
                              ? AppColors.navyRaised
                              : AppColors.creamRow,
                          child: Text(
                            name[0],
                            style: t.bodyStrong.copyWith(
                              color: isDark
                                  ? AppColors.cream
                                  : AppColors.navy,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(name, style: t.bodyStrong),
                              Text('Core Contributor', style: t.smallMuted),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
