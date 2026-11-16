// lib/core/widgets/border_beam.dart
//
// Flutter version of the "border-beam" effect: a short, colourful light that
// travels around the edge of a rounded shape. It follows the shape's real
// outline, so the beam has the same length on the long and short sides of a
// pill (a plain SweepGradient would stretch on wide shapes).
import 'dart:math' as math;
import 'dart:ui' show PathMetric;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Colours the beam passes through, tail to head.
/// Tail navy -> middle soft pink -> head hot pink #FF3D8B
const List<Color> kBeamColors = [
  AppColors.navy,
  Color(0xFFFFB3D9), // soft pink
  AppColors.hotPink,
];

class BorderBeam extends StatefulWidget {
  final Widget child;
  final double radius;
  final double strokeWidth;

  /// One lap around the border. Defaults to ~3 seconds.
  final Duration duration;

  /// Beam length as a share of the whole outline (0..1).
  final double beamFraction;
  final List<Color> colors;

  /// Colour of the always-visible hairline under the beam.
  final Color baseBorder;

  /// Fill behind the child.
  final Color fill;

  /// false = hairline only, beam hidden and animation stopped.
  final bool animate;

  /// Optional glow blur radius behind the head.
  final double glowBlurRadius;

  /// If true, beam intensity and glow are boosted (e.g. when field is focused).
  final bool isFocused;

  const BorderBeam({
    super.key,
    required this.child,
    required this.radius,
    required this.baseBorder,
    required this.fill,
    this.strokeWidth = 1.5,
    this.duration = const Duration(milliseconds: 3000),
    this.beamFraction = 0.25,
    this.colors = kBeamColors,
    this.animate = true,
    this.glowBlurRadius = 8.0,
    this.isFocused = false,
  });

  @override
  State<BorderBeam> createState() => _BorderBeamState();
}

class _BorderBeamState extends State<BorderBeam>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      _controller = AnimationController(vsync: this, duration: widget.duration)
        ..repeat();
    }
  }

  @override
  void didUpdateWidget(covariant BorderBeam oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && _controller == null) {
      _controller = AnimationController(vsync: this, duration: widget.duration)
        ..repeat();
    } else if (!widget.animate && _controller != null) {
      _controller!.dispose();
      _controller = null;
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    final childWithFill = DecoratedBox(
      decoration: BoxDecoration(
        color: widget.fill,
        borderRadius: BorderRadius.circular(widget.radius),
      ),
      child: widget.child,
    );

    if (reduceMotion || !widget.animate || _controller == null) {
      final borderCol = widget.isFocused ? AppColors.hotPink : widget.baseBorder;
      final borderWidth = widget.isFocused ? 2.0 : widget.strokeWidth;
      return RepaintBoundary(
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            border: Border.all(
              color: borderCol,
              width: borderWidth,
            ),
          ),
          child: childWithFill,
        ),
      );
    }

    return RepaintBoundary(
      child: CustomPaint(
        foregroundPainter: _BorderBeamPainter(
          animation: _controller!,
          radius: widget.radius,
          strokeWidth: widget.isFocused ? 2.0 : widget.strokeWidth,
          beamFraction: widget.beamFraction,
          colors: widget.colors,
          baseBorder: widget.baseBorder,
          glowBlurRadius: widget.glowBlurRadius,
          isFocused: widget.isFocused,
        ),
        child: childWithFill,
      ),
    );
  }
}

class _BorderBeamPainter extends CustomPainter {
  final Animation<double> animation;
  final double radius;
  final double strokeWidth;
  final double beamFraction;
  final List<Color> colors;
  final Color baseBorder;
  final double glowBlurRadius;
  final bool isFocused;

  _BorderBeamPainter({
    required this.animation,
    required this.radius,
    required this.strokeWidth,
    required this.beamFraction,
    required this.colors,
    required this.baseBorder,
    required this.glowBlurRadius,
    required this.isFocused,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(strokeWidth / 2),
      Radius.circular(math.max(0, radius - strokeWidth / 2)),
    );

    // 1. Base hairline
    final basePaint = Paint()
      ..color = baseBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawRRect(rrect, basePaint);

    // 2. Measure the rounded-rectangle perimeter
    final path = Path()..addRRect(rrect);
    final metrics = path.computeMetrics().toList();
    if (metrics.isEmpty) return;
    final metric = metrics.first;
    final total = metric.length;
    if (total <= 0) return;

    final beamLen = total * beamFraction;
    final head = (animation.value * total) % total;
    final tail = head - beamLen;

    // Faint blur glow behind the head
    if (glowBlurRadius > 0) {
      final headPos = metric.getTangentForOffset(head);
      if (headPos != null) {
        final glowPaint = Paint()
          ..color = AppColors.hotPink.withValues(alpha: isFocused ? 0.55 : 0.35)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, glowBlurRadius * (isFocused ? 1.5 : 1.0));
        canvas.drawCircle(headPos.position, isFocused ? 8.0 : 5.0, glowPaint);
      }
    }

    // 3. Draw gradient beam in steps
    final steps = math.max(16, (colors.length - 1) * 8);
    for (int i = 0; i < steps; i++) {
      final tStart = i / steps;
      final tEnd = (i + 1) / steps;
      final distStart = tail + beamLen * tStart;
      final distEnd = tail + beamLen * tEnd;

      final seg = _extractSegment(metric, total, distStart, distEnd);
      if (seg == null) continue;

      final color = _sampleGradient(colors, (tStart + tEnd) / 2);
      final segPaint = Paint()
        ..color = isFocused ? color : color.withValues(alpha: 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(seg, segPaint);
    }
  }

  Path? _extractSegment(
    PathMetric metric,
    double total,
    double startDist,
    double endDist,
  ) {
    double normStart = startDist % total;
    double normEnd = endDist % total;
    if (normStart < 0) normStart += total;
    if (normEnd < 0) normEnd += total;

    if (normStart < normEnd) {
      return metric.extractPath(normStart, normEnd);
    } else {
      final p = Path();
      p.addPath(metric.extractPath(normStart, total), Offset.zero);
      p.addPath(metric.extractPath(0, normEnd), Offset.zero);
      return p;
    }
  }

  Color _sampleGradient(List<Color> palette, double t) {
    final clamped = t.clamp(0.0, 1.0);
    final scaled = clamped * (palette.length - 1);
    final index = scaled.floor();
    final rem = scaled - index;
    if (index >= palette.length - 1) return palette.last;
    return Color.lerp(palette[index], palette[index + 1], rem)!;
  }

  @override
  bool shouldRepaint(covariant _BorderBeamPainter oldDelegate) => true;
}
