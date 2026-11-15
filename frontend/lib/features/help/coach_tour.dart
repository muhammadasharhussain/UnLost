// lib/features/help/coach_tour.dart
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import 'help_nudge.dart';

class TourStep {
  final GlobalKey targetKey;
  final String title;
  final String description;
  final IconData icon;

  const TourStep({
    required this.targetKey,
    required this.title,
    required this.description,
    required this.icon,
  });
}

class TourController {
  static const String prefKey = 'coach_tour_completed_v1';
  static bool sessionTourActive = false;

  static final GlobalKey postKey = GlobalKey(debugLabel: 'tour_post');
  static final GlobalKey searchKey = GlobalKey(debugLabel: 'tour_search');
  static final GlobalKey activityKey = GlobalKey(debugLabel: 'tour_activity');
  static final GlobalKey helpKey = GlobalKey(debugLabel: 'tour_help');

  static GlobalKey get dockKey => activityKey;

  static Future<bool> shouldShowTour() async {
    if (sessionTourActive) return false;
    try {
      final prefs = await SharedPreferences.getInstance();
      return !(prefs.getBool(prefKey) ?? false);
    } catch (_) {
      return false;
    }
  }

  static Future<void> markCompleted() async {
    sessionTourActive = false;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(prefKey, true);
      await prefs.setBool(HelpNudge.prefKey, true);
    } catch (_) {}
  }

  static Future<void> resetTour() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(prefKey, false);
    } catch (_) {}
  }

  static void start(
    BuildContext context, {
    bool isAdmin = false,
    VoidCallback? onComplete,
  }) {
    final steps = [
      TourStep(
        targetKey: postKey,
        title: 'Post (+)',
        description: 'Lost or found something? Start here.',
        icon: CupertinoIcons.add_circled,
      ),
      TourStep(
        targetKey: searchKey,
        title: 'Search',
        description: 'Check here first. Your item may already be found.',
        icon: CupertinoIcons.search,
      ),
      TourStep(
        targetKey: activityKey,
        title: isAdmin ? 'Admin Queues' : 'Activity',
        description: 'Track your posts, claims and pickup codes.',
        icon: CupertinoIcons.square_list,
      ),
      TourStep(
        targetKey: helpKey,
        title: 'Help',
        description: 'Stuck? Ask the UnLost assistant.',
        icon: CupertinoIcons.question_circle,
      ),
    ];

    sessionTourActive = true;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      builder: (ctx) => CoachTourOverlay(
        steps: steps,
        onDone: () async {
          Navigator.of(ctx, rootNavigator: true).pop();
          await markCompleted();
          onComplete?.call();
        },
      ),
    );
  }
}

class CoachTourOverlay extends StatefulWidget {
  final List<TourStep> steps;
  final VoidCallback onDone;

  const CoachTourOverlay({
    super.key,
    required this.steps,
    required this.onDone,
  });

  @override
  State<CoachTourOverlay> createState() => _CoachTourOverlayState();
}

class _CoachTourOverlayState extends State<CoachTourOverlay>
    with TickerProviderStateMixin {
  int _currentStep = 0;
  Rect? _prevRect;
  Rect? _currentRect;

  late final AnimationController _moveController;
  late final Animation<double> _moveAnimation;
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _moveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _moveAnimation = CurvedAnimation(
      parent: _moveController,
      curve: Curves.easeOutCubic,
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final r = _getTargetRect(widget.steps[_currentStep].targetKey);
      setState(() {
        _prevRect = r;
        _currentRect = r;
      });
      _moveController.value = 1.0;
    });
  }

  @override
  void dispose() {
    _moveController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Rect? _getTargetRect(GlobalKey key) {
    final currentContext = key.currentContext;
    if (currentContext == null) return null;
    final renderBox = currentContext.findRenderObject() as RenderBox?;
    if (renderBox == null || !renderBox.hasSize) return null;
    final offset = renderBox.localToGlobal(Offset.zero);
    return offset & renderBox.size;
  }

  void _goToStep(int nextIdx) {
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final oldRect = _currentRect ?? _getTargetRect(widget.steps[_currentStep].targetKey);
    final newRect = _getTargetRect(widget.steps[nextIdx].targetKey);

    setState(() {
      _prevRect = oldRect ?? newRect;
      _currentRect = newRect;
      _currentStep = nextIdx;
    });

    if (reduceMotion) {
      _moveController.value = 1.0;
    } else {
      _moveController.forward(from: 0.0);
    }
  }

  void _next() {
    if (_currentStep < widget.steps.length - 1) {
      _goToStep(_currentStep + 1);
    } else {
      widget.onDone();
    }
  }

  void _back() {
    if (_currentStep > 0) {
      _goToStep(_currentStep - 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.steps[_currentStep];
    final liveRect = _getTargetRect(step.targetKey) ?? _currentRect;
    final size = MediaQuery.sizeOf(context);
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    if (reduceMotion && _pulseController.isAnimating) {
      _pulseController.stop();
    } else if (!reduceMotion && !_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    }

    // Lavender-soft tooltip card: Indigo-deep text on lavender-soft passes > 12:1
    final cardTheme = AppTheme.light();
    final t = AppText(UnlostPalette.light);

    final targetCenter =
        liveRect != null ? liveRect.center : Offset(size.width / 2, size.height / 2);
    final isTargetInTopHalf = targetCenter.dy < size.height / 2;

    return Theme(
      data: cardTheme,
      child: Semantics(
        label:
            'Tour step ${_currentStep + 1} of ${widget.steps.length}: ${step.title}. ${step.description}',
        child: Stack(
          children: [
            // Dimmed indigo-deep overlay with spotlight cutout and pulsing mint ring
            AnimatedBuilder(
              animation: Listenable.merge([_moveAnimation, _pulseController]),
              builder: (context, _) {
                final interpolatedRect = (_prevRect != null && liveRect != null)
                    ? Rect.lerp(_prevRect, liveRect, _moveAnimation.value)
                    : liveRect;

                return CustomPaint(
                  size: size,
                  painter: _SpotlightCutoutPainter(
                    targetRect: interpolatedRect,
                    overlayColor: AppColors.indigoDeep.withValues(alpha: 0.82),
                    pulseValue: reduceMotion ? 0.5 : _pulseController.value,
                  ),
                );
              },
            ),

            // Tap outside advances step
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _next,
              ),
            ),

            // Lavender-soft tooltip card
            Positioned(
              left: math.max(16, math.min(size.width - 376, targetCenter.dx - 180)),
              width: math.min(360, size.width - 32),
              top: isTargetInTopHalf
                  ? math.min(
                      size.height - 240,
                      (liveRect?.bottom ?? targetCenter.dy) + 24,
                    )
                  : null,
              bottom: !isTargetInTopHalf
                  ? math.min(
                      size.height - 240,
                      size.height - (liveRect?.top ?? targetCenter.dy) + 24,
                    )
                  : null,
              child: Material(
                color: Colors.transparent,
                child: AnimatedBuilder(
                  animation: _moveAnimation,
                  builder: (context, child) {
                    final slideOffset = reduceMotion
                        ? 0.0
                        : (1.0 - _moveAnimation.value) * 16.0;
                    return Opacity(
                      opacity: reduceMotion ? 1.0 : _moveAnimation.value.clamp(0.0, 1.0),
                      child: Transform.translate(
                        offset: Offset(0, slideOffset),
                        child: child,
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.creamSurface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.hotPink,
                        width: 1.5,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x66000000),
                          blurRadius: 24,
                          offset: Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header row: icon + title + Skip button
                        Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.lightBorder),
                              ),
                              child: Icon(
                                step.icon,
                                size: 20,
                                color: AppColors.indigoDeep,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                step.title,
                                style: t.h3,
                              ),
                            ),
                            TextButton(
                              onPressed: widget.onDone,
                              child: Text(
                                'SKIP',
                                style: t.eyebrow,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          step.description,
                          style: t.bodyMuted,
                        ),
                        const SizedBox(height: 24),
                        // Footer row: step dots + Back / Next buttons
                        Row(
                          children: [
                            // Step dots
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: List.generate(widget.steps.length, (idx) {
                                final active = idx == _currentStep;
                                return AnimatedContainer(
                                  duration: reduceMotion
                                      ? Duration.zero
                                      : const Duration(milliseconds: 200),
                                  margin: const EdgeInsets.only(right: 6),
                                  width: active ? 18 : 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: active
                                        ? AppColors.mintInk
                                        : AppColors.indigoDeep.withValues(alpha: 0.25),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                );
                              }),
                            ),
                            const Spacer(),
                            if (_currentStep > 0) ...[
                              TextButton(
                                onPressed: _back,
                                child: Text(
                                  'Back',
                                  style: t.smallStrong,
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            ElevatedButton(
                              onPressed: _next,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.navy,
                                foregroundColor: AppColors.cream,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
                                ),
                                shape: const StadiumBorder(),
                              ),
                              child: Text(
                                _currentStep < widget.steps.length - 1
                                    ? 'Next'
                                    : 'Done',
                                style: t.smallStrong.copyWith(
                                  color: AppColors.cream,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpotlightCutoutPainter extends CustomPainter {
  final Rect? targetRect;
  final Color overlayColor;
  final double pulseValue;

  const _SpotlightCutoutPainter({
    required this.targetRect,
    required this.overlayColor,
    required this.pulseValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bgPath = Path()..addRect(Offset.zero & size);

    if (targetRect == null) {
      canvas.drawPath(bgPath, Paint()..color = overlayColor);
      return;
    }

    final paddedRect = targetRect!.inflate(8);
    final rrect = RRect.fromRectAndRadius(paddedRect, const Radius.circular(16));
    final cutoutPath = Path()..addRRect(rrect);

    final combinedPath = Path.combine(
      PathOperation.difference,
      bgPath,
      cutoutPath,
    );

    canvas.drawPath(combinedPath, Paint()..color = overlayColor);

    // Softly pulsing hot pink ring
    final pulseInflation = 4.0 + pulseValue * 6.0;
    final outerRRect = RRect.fromRectAndRadius(
      paddedRect.inflate(pulseInflation),
      const Radius.circular(20),
    );
    canvas.drawRRect(
      outerRRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = AppColors.hotPink.withValues(alpha: 0.55 - pulseValue * 0.35),
    );

    // Crisp inner hot pink spotlight border
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = AppColors.hotPink,
    );
  }

  @override
  bool shouldRepaint(covariant _SpotlightCutoutPainter oldDelegate) {
    return oldDelegate.targetRect != targetRect ||
        oldDelegate.overlayColor != overlayColor ||
        oldDelegate.pulseValue != pulseValue;
  }
}
