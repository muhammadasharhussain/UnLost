// lib/ui/profile/faqs_screen.dart
//
// FAQS SCREEN — ORDERED MOBILE SECTIONS:
// 1. FAQs Header: Campus verification overview
// 2. Accordion List: Expandable FAQ items

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/section_panel.dart';

class FaqsScreen extends StatelessWidget {
  const FaqsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.text;
    final isDark = context.isDarkMode;
    final p = context.palette;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text('FAQs', style: t.h3),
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
          // ── SECTION 1: HEADER ─────────────────────────────────────────
          SectionPanel(
            title: 'Campus Lost & Found FAQs',
            subtitle:
                'How verification, secret proof answers, and pickup codes work.',
            icon: CupertinoIcons.question_circle_fill,
            revealIndex: 0,
            child: const SizedBox.shrink(),
          ),

          // ── SECTION 2: ACCORDION LIST ─────────────────────────────────
          SectionPanel(
            title: 'Common Questions',
            revealIndex: 1,
            child: Column(
              children: List.generate(AppConstants.faqs.length, (index) {
                final item = AppConstants.faqs[index];
                final question = item['question']!;
                final answer = item['answer']!;

                return Theme(
                  data: Theme.of(context).copyWith(
                    dividerColor: Colors.transparent,
                  ),
                  child: ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    childrenPadding:
                        const EdgeInsets.only(bottom: 12, top: 4),
                    iconColor: isDark ? AppColors.hotPink : AppColors.pinkInk,
                    collapsedIconColor: p.textDim,
                    title: Text(
                      question,
                      style: t.bodyStrong,
                    ),
                    children: [
                      Text(
                        answer,
                        style: t.bodyMuted,
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
