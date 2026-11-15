// lib/features/reviews/reviews_widgets.dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/categories.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/review_model.dart';
import '../../providers/reviews_provider.dart';
import 'review_sheet.dart';

String _categoryName(String id) {
  try {
    return ItemCategories.getById(id).name;
  } catch (_) {
    return 'Item';
  }
}

/// One review row used on the profile and in the admin list.
/// Follows card spacing rules: padding 20, 12 between title and meta, 16 between blocks.
class ReviewTile extends StatelessWidget {
  final ReviewModel review;
  final bool showAbout;
  final bool showFlag;

  const ReviewTile({
    super.key,
    required this.review,
    this.showAbout = false,
    this.showFlag = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final flagged = showFlag && review.isFlaggedForAdmin;
    final errColor =
        AppColors.readable(AppColors.error, Theme.of(context).brightness);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: p.isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: flagged ? errColor : p.hairline,
          width: flagged ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StarRating(rating: review.rating, size: 16),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  showAbout
                      ? '${review.publicName} about ${review.aboutName.isEmpty ? "a student" : review.aboutName}'
                      : review.publicName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.h3,
                ),
              ),
              if (flagged)
                Text(
                  'FLAGGED',
                  style: t.eyebrow.copyWith(color: errColor),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${review.outcome} · ${_categoryName(review.itemCategory)} · ${DateFormat('MMM d').format(review.createdAt)}',
            style: t.smallMuted,
          ),
          if (review.comment.trim().isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              review.comment,
              style: t.body,
            ),
          ],
          if (review.tags.isNotEmpty) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final tag in review.tags)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: p.hairline),
                    ),
                    child: Text(tag.toUpperCase(), style: t.eyebrow),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Profile: average rating, count and the last 3 reviews about a user.
class UserReviewsSection extends StatefulWidget {
  final String userId;
  const UserReviewsSection({super.key, required this.userId});

  @override
  State<UserReviewsSection> createState() => _UserReviewsSectionState();
}

class _UserReviewsSectionState extends State<UserReviewsSection> {
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant UserReviewsSection old) {
    super.didUpdateWidget(old);
    if (old.userId != widget.userId) _load();
  }

  void _load() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ReviewsProvider>().loadForUser(widget.userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.text;
    final prov = context.watch<ReviewsProvider>();
    final reviews = prov.reviewsFor(widget.userId);
    final avg = prov.averageFor(widget.userId);
    final last3 = reviews.take(3).toList();

    final isLoading = prov.isUserLoading(widget.userId);
    final error = prov.userError(widget.userId);

    if (isLoading && reviews.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    if (error != null && reviews.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Could not load reviews: $error',
              style: t.smallMuted,
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => prov.loadForUser(widget.userId),
              child: Text('Retry', style: t.smallStrong),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              reviews.isEmpty ? '-' : avg.toStringAsFixed(1),
              style: t.displayMono,
            ),
            const SizedBox(width: 16),
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StarRating(rating: avg.round(), size: 16),
                  const SizedBox(height: 8),
                  Text(
                    '${reviews.length} REVIEW${reviews.length == 1 ? '' : 'S'}',
                    style: t.eyebrow,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (last3.isEmpty)
          Text(
            'No reviews yet. They appear here after a case is returned.',
            style: t.smallMuted,
          )
        else
          for (final r in last3) ...[
            ReviewTile(review: r),
            const SizedBox(height: 16),
          ],
      ],
    );
  }
}

/// Home: anonymised "Recently returned" grid inside a band.
class RecentlyReturnedStrip extends StatelessWidget {
  const RecentlyReturnedStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final reunions = context.watch<ReviewsProvider>().reunions;
    if (reunions.isEmpty) {
      return Center(
        child: Text(
          'Returned campus items will appear here.',
          style: t.bodyMuted,
        ),
      );
    }

    final accent = p.isDark ? AppColors.hotPink : AppColors.pinkInk;
    final preview = reunions.take(3).toList();

    return Column(
      children: [
        for (final r in preview) ...[
          Builder(
            builder: (context) {
              final quote = r.comment.trim().isEmpty
                  ? 'Item safely returned to its owner.'
                  : r.comment.trim();
              return Semantics(
                label:
                    '${r.publicName} got a ${_categoryName(r.itemCategory)} back. $quote',
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: p.isDark ? AppColors.darkCard : AppColors.lightCard,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: p.hairline, width: 1.0),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Icon(
                            CupertinoIcons.checkmark_seal,
                            size: 20,
                            color: accent,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${_categoryName(r.itemCategory).toUpperCase()} · RETURNED',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: t.eyebrow.copyWith(color: accent),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '\u201C$quote\u201D',
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: t.body,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              r.publicName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: t.smallMuted,
                            ),
                          ),
                          StarRating(rating: r.rating, size: 16),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

/// Admin area: every review, read-only. Flagged ones come first.
class AdminReviewsList extends StatefulWidget {
  const AdminReviewsList({super.key});

  @override
  State<AdminReviewsList> createState() => _AdminReviewsListState();
}

class _AdminReviewsListState extends State<AdminReviewsList> {
  bool _flaggedOnly = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ReviewsProvider>().loadAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final prov = context.watch<ReviewsProvider>();

    if (prov.isLoadingAll && prov.allReviews.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    if (prov.errorMessage != null) {
      return Text(
        prov.errorMessage!,
        style: t.smallMuted,
      );
    }

    final all = [...prov.allReviews];
    all.sort((a, b) {
      if (a.isFlaggedForAdmin != b.isFlaggedForAdmin) {
        return a.isFlaggedForAdmin ? -1 : 1;
      }
      return b.createdAt.compareTo(a.createdAt);
    });
    final flaggedCount = all.where((r) => r.isFlaggedForAdmin).length;
    final displayed =
        _flaggedOnly ? all.where((r) => r.isFlaggedForAdmin).toList() : all;

    if (all.isEmpty) {
      return Text(
        'No reviews yet.',
        style: t.smallMuted,
      );
    }

    Widget filterChip(String label, int count, bool active, VoidCallback onTap) {
      final border = active
          ? (p.isDark ? AppColors.mint : AppColors.mintInk)
          : p.hairline;
      final textColor = active
          ? (p.isDark ? AppColors.mint : AppColors.mintInk)
          : p.textDim;
      return GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: active
                ? (p.isDark
                    ? AppColors.darkCardSubtle
                    : AppColors.lightCardSubtle)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: border),
          ),
          child: Text(
            '$label ($count)',
            style: t.eyebrow.copyWith(color: textColor),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            filterChip('ALL', all.length, !_flaggedOnly, () {
              if (mounted) setState(() => _flaggedOnly = false);
            }),
            filterChip('FLAGGED', flaggedCount, _flaggedOnly, () {
              if (mounted) setState(() => _flaggedOnly = true);
            }),
          ],
        ),
        const SizedBox(height: 16),
        if (displayed.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'No flagged reviews.',
              style: t.smallMuted,
            ),
          )
        else
          Column(
            children: [
              for (final r in displayed) ...[
                ReviewTile(review: r, showAbout: true, showFlag: true),
                const SizedBox(height: 12),
              ],
            ],
          ),
      ],
    );
  }
}
