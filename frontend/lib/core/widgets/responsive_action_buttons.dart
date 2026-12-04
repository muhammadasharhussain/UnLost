// lib/core/widgets/responsive_action_buttons.dart
import 'package:flutter/material.dart';
import 'custom_button.dart';

class ActionButtonSpec {
  final String text;
  final ButtonVariant variant;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool isLoading;

  const ActionButtonSpec({
    required this.text,
    required this.onPressed,
    this.variant = ButtonVariant.primary,
    this.icon,
    this.isLoading = false,
  });
}

/// Responsive button group that stays strictly inside its parent card:
/// - Below 360px screen width (or when inner card width < 280px, or at large
///   text scale with 3+ buttons): renders a clean full-width vertical stack.
/// - Otherwise: renders a Row of Expanded buttons with minimum height 46px.
class ResponsiveActionButtons extends StatelessWidget {
  final List<ActionButtonSpec> buttons;
  final double minHeight;
  final double spacing;

  const ResponsiveActionButtons({
    super.key,
    required this.buttons,
    this.minHeight = 46.0,
    this.spacing = 8.0,
  });

  @override
  Widget build(BuildContext context) {
    if (buttons.isEmpty) return const SizedBox.shrink();

    final screenWidth = MediaQuery.sizeOf(context).width;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth;
        final stackVertically = screenWidth < 360.0 ||
            available < 270.0 ||
            (buttons.length >= 3 && (available < 320.0 || textScale >= 1.35)) ||
            (buttons.length >= 2 && textScale >= 1.45 && available < 310.0);

        if (stackVertically) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < buttons.length; i++) ...[
                CustomButton(
                  text: buttons[i].text,
                  variant: buttons[i].variant,
                  icon: buttons[i].icon,
                  isLoading: buttons[i].isLoading,
                  height: minHeight,
                  fullWidth: true,
                  onPressed: buttons[i].onPressed,
                ),
                if (i < buttons.length - 1) SizedBox(height: spacing),
              ],
            ],
          );
        }

        return Row(
          children: [
            for (int i = 0; i < buttons.length; i++) ...[
              Expanded(
                child: CustomButton(
                  text: buttons[i].text,
                  variant: buttons[i].variant,
                  icon: buttons[i].icon,
                  isLoading: buttons[i].isLoading,
                  height: minHeight,
                  fullWidth: true,
                  onPressed: buttons[i].onPressed,
                ),
              ),
              if (i < buttons.length - 1) SizedBox(width: spacing),
            ],
          ],
        );
      },
    );
  }
}
