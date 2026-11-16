// lib/core/widgets/beam_search_bar.dart
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'border_beam.dart';

class BeamColors {
  static const Color darkFill = AppColors.navy;
  static const Color darkBorder = AppColors.darkBorder;
  static const Color lightFill = AppColors.creamSurface;
  static const Color lightBorder = AppColors.creamBorder;

  static const Color darkHint = AppColors.darkTextTertiary;
  static const Color lightHint = AppColors.muted;

  static Color fill(bool dark) => dark ? darkFill : lightFill;
  static Color border(bool dark) => dark ? darkBorder : lightBorder;
  static Color hint(bool dark) => dark ? darkHint : lightHint;
}

class BeamSearchBar extends StatefulWidget {
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final VoidCallback? onTap;
  final String hint;
  final double height;
  final bool readOnly;
  final FocusNode? focusNode;
  final bool autofocus;

  const BeamSearchBar({
    super.key,
    this.controller,
    this.onChanged,
    this.onClear,
    this.onTap,
    this.hint = 'Search lost or found items...',
    this.height = 48,
    this.readOnly = false,
    this.focusNode,
    this.autofocus = false,
  });

  @override
  State<BeamSearchBar> createState() => _BeamSearchBarState();
}

class _BeamSearchBarState extends State<BeamSearchBar> {
  late FocusNode _focusNode;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    if (mounted && _isFocused != _focusNode.hasFocus) {
      setState(() => _isFocused = _focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    if (widget.focusNode == null) {
      _focusNode.dispose();
    } else {
      _focusNode.removeListener(_handleFocusChange);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final dark = p.isDark;
    final r = widget.height / 2;

    return SizedBox(
      height: widget.height,
      child: BorderBeam(
        radius: r,
        fill: BeamColors.fill(dark),
        baseBorder: BeamColors.border(dark),
        isFocused: _isFocused,
        child: Row(
          children: [
            const SizedBox(width: 16),
            Icon(CupertinoIcons.search, size: 20, color: _isFocused ? AppColors.hotPink : BeamColors.hint(dark)),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: widget.controller,
                focusNode: _focusNode,
                autofocus: widget.autofocus,
                readOnly: widget.readOnly,
                onTap: widget.onTap,
                onChanged: widget.onChanged,
                textInputAction: TextInputAction.search,
                cursorColor: AppColors.hotPink,
                style: t.body.copyWith(
                  color: dark ? AppColors.cream : AppColors.navy,
                ),
                decoration: InputDecoration(
                  isCollapsed: true,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  hintText: widget.hint,
                  hintStyle: t.bodyMuted.copyWith(
                    color: BeamColors.hint(dark),
                  ),
                ),
              ),
            ),
            if (widget.controller != null && !widget.readOnly)
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: widget.controller!,
                builder: (_, v, child) => v.text.isEmpty
                    ? const SizedBox(width: 16)
                    : IconButton(
                        tooltip: 'Clear search',
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          CupertinoIcons.clear_circled_solid,
                          size: 20,
                          color: BeamColors.hint(dark),
                        ),
                        onPressed: widget.onClear,
                      ),
              )
            else
              const SizedBox(width: 16),
          ],
        ),
      ),
    );
  }
}

class BeamSurface extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final double height;
  final double? width;
  final String? semanticLabel;

  const BeamSurface({
    super.key,
    required this.child,
    required this.onPressed,
    this.height = 54,
    this.width,
    this.semanticLabel,
  });

  @override
  State<BeamSurface> createState() => _BeamSurfaceState();
}

class _BeamSurfaceState extends State<BeamSurface> {
  bool _hover = false, _focus = false, _down = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final dark = p.isDark;
    final enabled = widget.onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      child: Opacity(
        opacity: enabled ? 1 : 0.5,
        child: SizedBox(
          width: widget.width,
          height: widget.height,
          child: FocusableActionDetector(
            enabled: enabled,
            mouseCursor:
                enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
            onShowHoverHighlight: (v) => setState(() => _hover = v),
            onShowFocusHighlight: (v) => setState(() => _focus = v),
            actions: {
              ActivateIntent: CallbackAction<ActivateIntent>(
                onInvoke: (_) {
                  widget.onPressed?.call();
                  return null;
                },
              ),
            },
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: enabled ? (_) => setState(() => _down = true) : null,
              onTapCancel: () => setState(() => _down = false),
              onTapUp: (_) => setState(() => _down = false),
              onTap: widget.onPressed,
              child: BorderBeam(
                radius: widget.height / 2,
                fill: BeamColors.fill(dark),
                baseBorder: BeamColors.border(dark),
                animate: enabled && (_hover || _focus || _down),
                child: Center(
                  child: DefaultTextStyle.merge(
                    style: t.bodyMedium,
                    child: IconTheme.merge(
                      data: IconThemeData(color: p.text, size: 20),
                      child: widget.child,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
