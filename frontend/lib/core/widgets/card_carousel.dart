// lib/core/widgets/card_carousel.dart
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Clean fintech big card carousel:
/// Horizontal sliding cards, 1 card plus a peek of the next, snap and page dots.
/// Same height across cards, never overlapping.
class CardCarousel extends StatefulWidget {
  final List<Widget> children;
  final double cardWidthFraction;
  final double gap;
  final EdgeInsets padding;
  final double? height;

  const CardCarousel({
    super.key,
    required this.children,
    this.cardWidthFraction = 0.88,
    this.gap = 12.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    this.height,
  });

  @override
  State<CardCarousel> createState() => _CardCarouselState();
}

class _CardCarouselState extends State<CardCarousel> {
  late final PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      viewportFraction: widget.cardWidthFraction.clamp(0.75, 0.92),
    )..addListener(() {
        final next = _pageController.page?.round() ?? 0;
        if (next != _currentPage && mounted) {
          setState(() => _currentPage = next);
        }
      });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.children.isEmpty) return const SizedBox.shrink();

    final isDark = context.isDarkMode;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final screenWidth = MediaQuery.sizeOf(context).width;

    // Under narrow widths (< 360px) or large text scales (> 1.15x), stack cards
    // vertically so multi-line wrapped status text never overflows a fixed height.
    if (screenWidth < 360.0 || textScale > 1.15) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < widget.children.length; i++) ...[
            widget.children[i],
            if (i < widget.children.length - 1) SizedBox(height: widget.gap),
          ],
        ],
      );
    }

    final effectiveHeight = math.max(widget.height ?? 330.0, 360.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: effectiveHeight,
          child: PageView.builder(
            controller: _pageController,
            padEnds: false,
            physics: const BouncingScrollPhysics(),
            itemCount: widget.children.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: EdgeInsets.only(
                  left: index == 0 ? widget.padding.left : widget.gap / 2,
                  right: index == widget.children.length - 1
                      ? widget.padding.right
                      : widget.gap / 2,
                ),
                child: widget.children[index],
              );
            },
          ),
        ),
        if (widget.children.length > 1) ...[
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              math.min(widget.children.length, 6),
              (i) {
                final isSelected = i == _currentPage.clamp(0, 5);
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: isSelected ? 16 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? (isDark ? AppColors.white : AppColors.black)
                        : (isDark ? AppColors.darkBorder : AppColors.border),
                    borderRadius: BorderRadius.circular(3),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}
