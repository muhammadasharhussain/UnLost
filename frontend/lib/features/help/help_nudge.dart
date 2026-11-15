// lib/features/help/help_nudge.dart
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

class HelpNudge extends StatefulWidget {
  final Widget Function(BuildContext context, VoidCallback dismissNudge) builder;

  const HelpNudge({super.key, required this.builder});

  static const String prefKey = 'help_nudge_seen_v1';
  static bool _handledThisSession = false;

  @override
  State<HelpNudge> createState() => _HelpNudgeState();
}

class _HelpNudgeState extends State<HelpNudge> {
  bool _visible = false;
  Timer? _showTimer;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    if (HelpNudge._handledThisSession) return;

    bool seen = false;
    try {
      final prefs = await SharedPreferences.getInstance();
      seen = prefs.getBool(HelpNudge.prefKey) ?? false;
    } catch (_) {
      seen = false;
    }
    if (seen) {
      HelpNudge._handledThisSession = true;
      return;
    }

    _showTimer = Timer(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      HelpNudge._handledThisSession = true;
      setState(() => _visible = true);
      _hideTimer = Timer(const Duration(seconds: 10), _dismiss);
    });
  }

  Future<void> _markSeen() async {
    HelpNudge._handledThisSession = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(HelpNudge.prefKey, true);
    } catch (_) {}
  }

  void _dismiss() {
    _showTimer?.cancel();
    _hideTimer?.cancel();
    if (mounted && _visible) setState(() => _visible = false);
    _markSeen();
  }

  @override
  void dispose() {
    _showTimer?.cancel();
    _hideTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final accent = p.isDark ? AppColors.mint : AppColors.mintInk;
    final bg = p.isDark ? AppColors.darkCard : AppColors.white;
    final duration =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 220);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        IgnorePointer(
          ignoring: !_visible,
          child: AnimatedOpacity(
            opacity: _visible ? 1 : 0,
            duration: duration,
            child: AnimatedSlide(
              offset: _visible || reduceMotion
                  ? Offset.zero
                  : const Offset(0, 0.25),
              duration: duration,
              curve: Curves.easeOut,
              child: _visible
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Semantics(
                        liveRegion: true,
                        label: 'New here? Tap Help',
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            GestureDetector(
                              onTap: _dismiss,
                              child: Container(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 8, 8, 8),
                                decoration: BoxDecoration(
                                  color: bg,
                                  borderRadius: BorderRadius.circular(12),
                                  border:
                                      Border.all(color: accent, width: 1.5),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'NEW HERE? TAP HELP',
                                      style: t.eyebrow.copyWith(color: p.text),
                                    ),
                                    const SizedBox(width: 8),
                                    Semantics(
                                      button: true,
                                      label: 'Dismiss tip',
                                      child: Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                        color: p.textDim,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: -6,
                              right: 22,
                              child: Transform.rotate(
                                angle: math.pi / 4,
                                child: Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: bg,
                                    border: Border(
                                      right: BorderSide(
                                        color: accent,
                                        width: 1.5,
                                      ),
                                      bottom: BorderSide(
                                        color: accent,
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ),
        widget.builder(context, _dismiss),
      ],
    );
  }
}
