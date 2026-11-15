// lib/ui/reviews/reviews_screen.dart
//
// REVIEWS SCREEN — ORDERED MOBILE SECTIONS:
// 1. My Reputation: Rating summary and total count
// 2. Reviews About Me: Handover reviews for current user
// 3. Campus Reunions: Campus-wide completed handovers

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/section_panel.dart';
import '../../features/reviews/reviews_widgets.dart';
import '../../providers/auth_provider.dart';
import '../../providers/reviews_provider.dart';

class ReviewsScreen extends StatefulWidget {
  const ReviewsScreen({super.key});

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  String? _lastUserId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reload());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final userId = context.read<AuthProvider>().currentUser?.id;
    if (userId != _lastUserId) {
      _lastUserId = userId;
      WidgetsBinding.instance.addPostFrameCallback((_) => _reload());
    }
  }

  Future<void> _reload() async {
    if (!mounted) return;
    final userId = context.read<AuthProvider>().currentUser?.id;
    final reviews = context.read<ReviewsProvider>();
    await Future.wait([
      reviews.loadReunions(),
      if (userId != null) reviews.loadForUser(userId),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final reviewsProv = context.watch<ReviewsProvider>();

    final userId = auth.currentUser?.id;
    final userReviews =
        userId != null ? reviewsProv.reviewsFor(userId) : <dynamic>[];
    final campusReunions = reviewsProv.reunions;

    final avgRating = reviewsProv.averageFor(userId ?? '');
    final t = context.text;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text('Community Reviews', style: t.h3),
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
          // ── SECTION 1: REPUTATION SUMMARY ────────────────────────────
          SectionPanel(
            title: 'My Reputation',
            subtitle: 'Average handover rating',
            icon: CupertinoIcons.star_fill,
            revealIndex: 0,
            child: Row(
              children: [
                const Icon(CupertinoIcons.star_fill,
                    size: 32, color: AppColors.mint),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      avgRating > 0 ? avgRating.toStringAsFixed(1) : '5.0',
                      style: t.display.copyWith(fontSize: 28),
                    ),
                    Text(
                      '${userReviews.length} verified handovers',
                      style: t.smallMuted,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ── SECTION 2: REVIEWS ABOUT ME ──────────────────────────────
          SectionPanel(
            title: 'Reviews About Me',
            subtitle: 'Feedback from campus students',
            icon: CupertinoIcons.person_crop_circle_badge_checkmark,
            revealIndex: 1,
            child: userReviews.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'No reviews received yet.',
                      style: t.bodyMuted,
                    ),
                  )
                : Column(
                    children: [
                      for (final r in userReviews)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: ReviewTile(review: r),
                        ),
                    ],
                  ),
          ),

          // ── SECTION 3: CAMPUS REUNIONS ───────────────────────────────
          if (campusReunions.isNotEmpty)
            SectionPanel(
              title: 'Recent Campus Reunions',
              subtitle: 'Successful handovers across campus',
              icon: CupertinoIcons.sparkles,
              revealIndex: 2,
              child: Column(
                children: [
                  for (final r in campusReunions.take(5))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: ReviewTile(review: r),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
