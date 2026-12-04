// lib/core/widgets/staggered_reveal.dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Short fade-through route transition for splash -> sign-in -> home.
/// Respects MediaQuery.disableAnimations (instant when reduced motion is on).
class FadeThroughRoute<T> extends PageRouteBuilder<T> {
  FadeThroughRoute({
    required WidgetBuilder builder,
    Duration duration = const Duration(milliseconds: 260),
  }) : super(
          transitionDuration: duration,
          reverseTransitionDuration: const Duration(milliseconds: 200),
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final reduceMotion =
                MediaQuery.maybeOf(context)?.disableAnimations ?? false;
            if (reduceMotion) return child;
            final fadeIn = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            );
            final scaleIn = Tween<double>(begin: 0.97, end: 1.0).animate(fadeIn);
            return FadeTransition(
              opacity: fadeIn,
              child: ScaleTransition(
                scale: scaleIn,
                child: child,
              ),
            );
          },
        );
}

/// Reusable opacity + slide-up reveal driven either by an external master
/// [progress] animation (0..1) or its own lightweight controller.
/// Uses only Transform / Opacity inside a RepaintBoundary (no parent rebuilds).
class StaggeredReveal extends StatefulWidget {
  final Widget child;

  /// Optional external master animation (0.0 -> 1.0). When provided, [start]
  /// and [end] define this item's interval on the master timeline.
  final Animation<double>? progress;
  final double start;
  final double end;

  /// Used only when [progress] is null (standalone first-view reveal).
  final Duration delay;
  final Duration duration;
  final double slideOffsetY;
  final double beginScale;

  const StaggeredReveal({
    super.key,
    required this.child,
    this.progress,
    this.start = 0.0,
    this.end = 1.0,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 360),
    this.slideOffsetY = 14.0,
    this.beginScale = 1.0,
  });

  @override
  State<StaggeredReveal> createState() => _StaggeredRevealState();
}

class _StaggeredRevealState extends State<StaggeredReveal>
    with SingleTickerProviderStateMixin {
  AnimationController? _ownController;

  @override
  void initState() {
    super.initState();
    if (widget.progress == null) {
      final totalMs = widget.delay.inMilliseconds + widget.duration.inMilliseconds;
      _ownController = AnimationController(
        vsync: this,
        duration: Duration(milliseconds: totalMs > 0 ? totalMs : 1),
      )..forward();
    }
  }

  @override
  void dispose() {
    _ownController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) return widget.child;

    final Animation<double> source;
    final double intervalStart;
    final double intervalEnd;

    if (widget.progress != null) {
      source = widget.progress!;
      intervalStart = widget.start.clamp(0.0, 0.99);
      intervalEnd = widget.end.clamp(intervalStart + 0.01, 1.0);
    } else {
      source = _ownController!;
      final totalMs =
          (widget.delay.inMilliseconds + widget.duration.inMilliseconds)
              .clamp(1, 10000);
      intervalStart = (widget.delay.inMilliseconds / totalMs).clamp(0.0, 0.99);
      intervalEnd = 1.0;
    }

    final curved = CurvedAnimation(
      parent: source,
      curve: Interval(intervalStart, intervalEnd, curve: Curves.easeOutCubic),
    );

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: curved,
        child: widget.child,
        builder: (context, child) {
          final v = curved.value;
          final dy = (1.0 - v) * widget.slideOffsetY;
          final scale = widget.beginScale + (1.0 - widget.beginScale) * v;
          Widget current = Transform.translate(
            offset: Offset(0, dy),
            child: child,
          );
          if (widget.beginScale != 1.0) {
            current = Transform.scale(scale: scale, child: current);
          }
          return Opacity(
            opacity: v.clamp(0.0, 1.0),
            child: current,
          );
        },
      ),
    );
  }
}

enum AnimatedTextMode { letters, words }

/// Reusable staggered text reveal:
/// - [AnimatedTextMode.letters]: letters appear one by one with fade, 12px rise,
///   and slight scale-in (e.g. "UnLost" wordmark).
/// - [AnimatedTextMode.words]: words appear one by one with fade and slide-up
///   (e.g. sign-in headline).
class AnimatedText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final Animation<double> progress;
  final AnimatedTextMode mode;
  final double startFraction;
  final double staggerFraction;
  final double itemSpanFraction;
  final double risePx;
  final double beginScale;
  final WrapAlignment alignment;
  final Widget? trailing;
  final double? trailingStartFraction;

  const AnimatedText({
    super.key,
    required this.text,
    required this.style,
    required this.progress,
    this.mode = AnimatedTextMode.words,
    this.startFraction = 0.0,
    this.staggerFraction = 0.05,
    this.itemSpanFraction = 0.16,
    this.risePx = 12.0,
    this.beginScale = 1.0,
    this.alignment = WrapAlignment.center,
    this.trailing,
    this.trailingStartFraction,
  });

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    final tokens = mode == AnimatedTextMode.letters
        ? text.split('')
        : text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

    if (reduceMotion) {
      if (trailing == null) {
        return Text(text, style: style, textAlign: TextAlign.center);
      }
      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(text, style: style),
          trailing!,
        ],
      );
    }

    if (mode == AnimatedTextMode.letters) {
      return RepaintBoundary(
        child: Semantics(
          label: text,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              for (int i = 0; i < tokens.length; i++)
                _buildToken(
                  token: tokens[i],
                  start: (startFraction + i * staggerFraction).clamp(0.0, 0.92),
                  end: (startFraction + i * staggerFraction + itemSpanFraction)
                      .clamp(0.05, 1.0),
                ),
              if (trailing != null)
                _buildTrailing(
                  start: (trailingStartFraction ??
                          (startFraction + tokens.length * staggerFraction))
                      .clamp(0.0, 0.92),
                  end: ((trailingStartFraction ??
                              (startFraction +
                                  tokens.length * staggerFraction)) +
                          0.14)
                      .clamp(0.08, 1.0),
                ),
            ],
          ),
        ),
      );
    }

    return RepaintBoundary(
      child: Semantics(
        label: text,
        child: Wrap(
          alignment: alignment,
          spacing: 6,
          runSpacing: 2,
          children: [
            for (int i = 0; i < tokens.length; i++)
              _buildToken(
                token: tokens[i],
                start: (startFraction + i * staggerFraction).clamp(0.0, 0.92),
                end: (startFraction + i * staggerFraction + itemSpanFraction)
                    .clamp(0.05, 1.0),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildToken({
    required String token,
    required double start,
    required double end,
  }) {
    final anim = CurvedAnimation(
      parent: progress,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
    return AnimatedBuilder(
      animation: anim,
      child: Text(token, style: style),
      builder: (context, child) {
        final v = anim.value;
        final dy = (1.0 - v) * risePx;
        final scale = beginScale + (1.0 - beginScale) * v;
        Widget w = Transform.translate(offset: Offset(0, dy), child: child);
        if (beginScale != 1.0) {
          w = Transform.scale(scale: scale, child: w);
        }
        return Opacity(opacity: v.clamp(0.0, 1.0), child: w);
      },
    );
  }

  Widget _buildTrailing({required double start, required double end}) {
    final bounce = CurvedAnimation(
      parent: progress,
      curve: Interval(start, end, curve: Curves.easeOutBack),
    );
    final fade = CurvedAnimation(
      parent: progress,
      curve: Interval(start, (start + 0.08).clamp(0.05, 1.0),
          curve: Curves.easeOut),
    );
    return AnimatedBuilder(
      animation: progress,
      child: trailing,
      builder: (context, child) {
        return Opacity(
          opacity: fade.value.clamp(0.0, 1.0),
          child: Transform.scale(
            scale: bounce.value.clamp(0.0, 1.25),
            child: child,
          ),
        );
      },
    );
  }
}

/// Animated "UnLost." wordmark with 60ms letter stagger (fade + 12px rise +
/// scale-in) and a bouncing hot-pink dot at the end.
class AnimatedWordmark extends StatelessWidget {
  final Animation<double> progress;
  final double fontSize;
  final Color color;
  final double totalDurationMs;

  const AnimatedWordmark({
    super.key,
    required this.progress,
    this.fontSize = 36,
    this.color = AppColors.cream,
    this.totalDurationMs = 1400,
  });

  @override
  Widget build(BuildContext context) {
    final stagger = 60.0 / totalDurationMs; // ~0.043
    final span = 220.0 / totalDurationMs; // ~0.157
    return AnimatedText(
      text: 'UnLost',
      mode: AnimatedTextMode.letters,
      progress: progress,
      startFraction: 0.0,
      staggerFraction: stagger,
      itemSpanFraction: span,
      risePx: 12.0,
      beginScale: 0.88,
      style: TextStyle(
        fontFamily: AppText.displayFamily,
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
        color: color,
      ),
      trailing: Container(
        width: fontSize * 0.28,
        height: fontSize * 0.28,
        margin: const EdgeInsets.only(left: 2),
        decoration: const BoxDecoration(
          color: AppColors.hotPink,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
