// lib/core/widgets/custom_button.dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

enum ButtonVariant { primary, secondary, outline, danger, destructive, glow, glowGlass }

/// Accessible UnLost button using palette tokens only:
/// - Primary: Navy pill with Cream text (light) / Cream pill with Navy text (dark)
/// - Secondary: CreamRow with Navy text (light) / NavyElevated with Cream text + border (dark)
/// - Outline: Transparent with >= 3:1 hairline border
/// - Danger / Destructive: Deep Red (#B91C1C) with CreamSurface text (5.9:1)
/// - Glow: HotPink with NavyDeep text (5.5:1)
/// - Disabled: Palette disabledBg with disabledFg (>= 5.7:1)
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
    final isDisabled = widget.onPressed == null && !widget.isLoading;

    Color bg;
    Color fg;
    BorderSide borderSide = BorderSide.none;

    if (isDisabled) {
      bg = p.disabledBg;
      fg = p.disabledFg;
      borderSide = BorderSide(color: p.hairline, width: 1.0);
    } else {
      switch (widget.variant) {
        case ButtonVariant.primary:
          bg = isDark ? AppColors.creamSurface : AppColors.navy;
          fg = isDark ? AppColors.navy : AppColors.cream;
          break;
        case ButtonVariant.secondary:
          bg = p.secondaryBtnBg;
          fg = p.secondaryBtnFg;
          borderSide = BorderSide(color: p.secondaryBtnBorder, width: 1.2);
          break;
        case ButtonVariant.outline:
          bg = Colors.transparent;
          fg = p.text;
          borderSide = BorderSide(color: p.hairline, width: 1.2);
          break;
        case ButtonVariant.danger:
        case ButtonVariant.destructive:
          bg = AppColors.error;
          fg = AppColors.creamSurface;
          break;
        case ButtonVariant.glow:
        case ButtonVariant.glowGlass:
          bg = AppColors.hotPink;
          fg = AppColors.onPink;
          break;
      }
    }

    final effectiveWidth = widget.fullWidth ? double.infinity : widget.width;

    return AnimatedScale(
      scale: (_pressed && !isDisabled) ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOutCubic,
      child: SizedBox(
        width: effectiveWidth,
        height: widget.height,
        child: Material(
          color: bg,
          borderRadius: BorderRadius.circular(widget.height / 2),
          child: InkWell(
            onTap: (widget.isLoading || isDisabled) ? null : widget.onPressed,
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
