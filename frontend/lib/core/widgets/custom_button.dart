// lib/core/widgets/custom_button.dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

enum ButtonVariant { primary, secondary, outline, danger, destructive, glow, glowGlass }

/// Clean fintech mobile button:
/// Primary = Black pill with white text
/// Secondary = Row surface with black text
/// Outline = Transparent with hairline border
/// Danger = Red error pill
class CustomButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final ButtonVariant variant;
  final IconData? icon;
  final double? width;
  final double height;
  final bool fullWidth;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.variant = ButtonVariant.primary,
    this.icon,
    this.width,
    this.height = 50.0,
    this.fullWidth = true,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final isDark = context.isDarkMode;

    Color bg;
    Color fg;
    BorderSide borderSide = BorderSide.none;

    switch (widget.variant) {
      case ButtonVariant.primary:
        bg = isDark ? AppColors.creamSurface : AppColors.navy;
        fg = isDark ? AppColors.navy : AppColors.cream;
        break;
      case ButtonVariant.secondary:
        bg = isDark ? AppColors.navyRaised : AppColors.creamRow;
        fg = isDark ? AppColors.cream : AppColors.navy;
        break;
      case ButtonVariant.outline:
        bg = Colors.transparent;
        fg = p.text;
        borderSide = BorderSide(color: p.hairline, width: 1.0);
        break;
      case ButtonVariant.danger:
      case ButtonVariant.destructive:
        bg = AppColors.error;
        fg = AppColors.white;
        break;
      case ButtonVariant.glow:
      case ButtonVariant.glowGlass:
        bg = isDark ? AppColors.white : AppColors.black;
        fg = isDark ? AppColors.black : AppColors.white;
        break;
    }

    final effectiveWidth = widget.fullWidth ? double.infinity : widget.width;

    return AnimatedScale(
      scale: _pressed ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOutCubic,
      child: SizedBox(
        width: effectiveWidth,
        height: widget.height,
        child: Material(
          color: bg,
          borderRadius: BorderRadius.circular(widget.height / 2),
          child: InkWell(
            onTap: widget.isLoading ? null : widget.onPressed,
            onHighlightChanged: (h) => setState(() => _pressed = h),
            borderRadius: BorderRadius.circular(widget.height / 2),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(widget.height / 2),
                border: borderSide != BorderSide.none
                    ? Border.fromBorderSide(borderSide)
                    : null,
              ),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: widget.isLoading
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(fg),
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (widget.icon != null) ...[
                          Icon(widget.icon, size: 18, color: fg),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Text(
                            widget.text,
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
    );
  }
}
