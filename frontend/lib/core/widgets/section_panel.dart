// lib/core/widgets/section_panel.dart
import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Clean fintech mobile section container:
/// - Rounded 24px white container on grey page background
/// - 16px side margins and 12px gaps
/// - Bold title left, optional action right ("See all", "+ New", "Edit")
/// - 50ms stagger entrance animation
class SectionPanel extends StatefulWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? action;
  final VoidCallback? onActionTap;
  final String? actionLabel;
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? customPanelColor;
  final Color? customBorderColor;
  final int revealIndex;

  const SectionPanel({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.action,
    this.onActionTap,
    this.actionLabel,
    required this.child,
    this.padding,
    this.margin,
    this.customPanelColor,
    this.customBorderColor,
    this.revealIndex = 0,
  });

  @override
  State<SectionPanel> createState() => _SectionPanelState();
}

class _SectionPanelState extends State<SectionPanel>
    with SingleTickerProviderStateMixin {
  AnimationController? _animController;
  Animation<double>? _fade;
  Animation<Offset>? _slide;
  Timer? _delayTimer;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    final curved = CurvedAnimation(
      parent: _animController!,
      curve: Curves.easeOutCubic,
    );
    _fade = Tween<double>(begin: 0.0, end: 1.0).animate(curved);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(curved);

    final delay = (widget.revealIndex * 50).clamp(0, 300);
    if (delay > 0) {
      _delayTimer = Timer(Duration(milliseconds: delay), () {
        if (mounted && _animController != null) {
          _animController!.forward();
        }
      });
    } else {
      _animController!.forward();
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _animController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final p = context.palette;
    final t = context.text;
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    final bgColor = widget.customPanelColor ??
        (isDark ? AppColors.navy : AppColors.creamSurface);
    final borderColor = widget.customBorderColor ??
        (isDark ? AppColors.darkBorder : AppColors.creamBorder);

    final panelContent = Container(
      width: double.infinity,
      margin: widget.margin ??
          const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: widget.padding ?? const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor, width: 1.0),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withValues(alpha: 0.25) : p.shadow,
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Section Header Row
          if (widget.title.isNotEmpty || widget.action != null || widget.actionLabel != null) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (widget.icon != null) ...[
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.navyRaised : AppColors.creamRow,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      widget.icon,
                      size: 16,
                      color: isDark ? AppColors.cream : AppColors.navy,
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.title,
                        style: t.h3,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (widget.subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          widget.subtitle!,
                          style: t.smallMuted,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                if (widget.action != null)
                  widget.action!
                else if (widget.actionLabel != null && widget.onActionTap != null)
                  CupertinoButton(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    minimumSize: const Size(28, 28),
                    onPressed: widget.onActionTap,
                    child: Text(
                      widget.actionLabel!,
                      style: t.smallStrong.copyWith(
                        color: isDark ? AppColors.white : AppColors.black,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
          ],

          // Content body
          widget.child,
        ],
      ),
    );

    if (reduceMotion || _animController == null) {
      return panelContent;
    }

    return FadeTransition(
      opacity: _fade!,
      child: SlideTransition(
        position: _slide!,
        child: panelContent,
      ),
    );
  }
}
