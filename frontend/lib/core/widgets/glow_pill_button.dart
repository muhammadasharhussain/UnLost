// lib/core/widgets/glow_pill_button.dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

enum GlowTone { primary, glass, danger }

class GlowPillButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final GlowTone tone;
  final double height;
  final double? width;
  final bool isLoading;

  const GlowPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.tone = GlowTone.primary,
    this.height = 48,
    this.width,
    this.isLoading = false,
  });

  @override
  State<GlowPillButton> createState() => _GlowPillButtonState();
}

class _GlowPillButtonState extends State<GlowPillButton> {
  bool _hover = false, _down = false;

  static final _primary = [AppColors.navy, AppColors.navyRaised];
  static final _danger = [AppColors.errorInk, AppColors.error];

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final enabled = widget.onPressed != null && !widget.isLoading;
    final glass = widget.tone == GlowTone.glass;
    final colors = widget.tone == GlowTone.danger ? _danger : _primary;
    final glow =
        widget.tone == GlowTone.danger ? AppColors.error : AppColors.hotPink;
    final fg = glass
        ? p.text
        : (widget.tone == GlowTone.danger ? AppColors.cream : AppColors.cream);
    final r = BorderRadius.circular(widget.height / 2);

    final decoration = glass
        ? BoxDecoration(
            borderRadius: r,
            color: p.isDark ? AppColors.darkCard : AppColors.lightCardSubtle,
            border: Border.all(
              color:
                  _hover ? AppColors.mint.withValues(alpha: 0.7) : p.hairline,
            ),
          )
        : BoxDecoration(
            borderRadius: r,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            ),
            border: Border.all(color: AppColors.white.withValues(alpha: 0.25)),
            boxShadow: [
              BoxShadow(
                color: glow.withValues(alpha: _hover ? 0.42 : 0.26),
                blurRadius: _hover ? 24 : 18,
                offset: const Offset(0, 8),
              ),
            ],
          );

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: Opacity(
        opacity: widget.onPressed == null ? 0.5 : 1,
        child: AnimatedScale(
          scale: _down ? 0.97 : 1,
          duration: const Duration(milliseconds: 110),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: widget.width,
            height: widget.height,
            decoration: decoration,
            child: ClipRRect(
              borderRadius: r,
              child: Stack(
                children: [
                  if (!glass)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              center: const Alignment(-0.7, -1.2),
                              radius: 1.3,
                              colors: [
                                AppColors.white.withValues(alpha: 0.24),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      customBorder: const StadiumBorder(),
                      onTap: enabled ? widget.onPressed : null,
                      onHover: (v) => setState(() => _hover = v),
                      onHighlightChanged: (v) => setState(() => _down = v),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: widget.isLoading
                              ? SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(fg),
                                  ),
                                )
                              : Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (widget.icon != null) ...[
                                      Icon(widget.icon, size: 20, color: fg),
                                      const SizedBox(width: 8),
                                    ],
                                    Flexible(
                                      child: Text(
                                        widget.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: t.bodyStrong.copyWith(color: fg),
                                      ),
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
          ),
        ),
      ),
    );
  }
}
