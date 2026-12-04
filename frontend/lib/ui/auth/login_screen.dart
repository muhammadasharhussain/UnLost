// lib/ui/auth/login_screen.dart
//
// SIGN-IN SCREEN — STAGED 1.4s ENTRANCE:
// - Navy background (#07122B) with a very soft pink radial glow that slowly drifts
// - Wordmark "UnLost" letters stagger 60ms (fade + 12px rise + scale) + bouncing pink dot
// - Headline reveals word by word (70ms stagger) + tagline fade-in
// - Form fields & buttons slide up with fade (80ms stagger) + one-time soft pink pulse on primary button
// - Played once per launch; tap anywhere to skip; instant under MediaQuery.disableAnimations

import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/section_panel.dart';
import '../../core/widgets/staggered_reveal.dart';
import '../../providers/auth_provider.dart';
import '../home/main_shell_screen.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  /// Resets the once-per-launch entrance flag (for automated tests).
  @visibleForTesting
  static void resetEntranceForTest() {
    _LoginScreenState._hasPlayedOnce = false;
  }

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  static bool _hasPlayedOnce = false;

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  late final AnimationController _entranceController;
  late final AnimationController _glowDriftController;
  bool _didStartEntrance = false;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _glowDriftController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    if (!_didStartEntrance) {
      _didStartEntrance = true;
      if (reduceMotion || _hasPlayedOnce) {
        _entranceController.value = 1.0;
      } else {
        _hasPlayedOnce = true;
        _entranceController.forward();
      }
    }

    if (reduceMotion) {
      if (_glowDriftController.isAnimating) {
        _glowDriftController.stop();
      }
    } else if (!_glowDriftController.isAnimating) {
      _glowDriftController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _glowDriftController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _skipEntrance() {
    if (_entranceController.value < 1.0) {
      _entranceController.value = 1.0;
    }
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    HapticFeedback.mediumImpact();

    final auth = context.read<AuthProvider>();
    final success = await auth.login(
      _emailController.text.trim(),
      _passwordController.text,
    );

    if (success && mounted) {
      Navigator.of(context).pushReplacement(
        FadeThroughRoute(builder: (_) => const MainShellScreen()),
      );
    }
  }

  void _fillStudentCredentials() {
    HapticFeedback.selectionClick();
    setState(() {
      _emailController.text = 'terry@campus.edu';
      _passwordController.text = 'student123';
    });
  }

  void _fillAdminCredentials() {
    HapticFeedback.selectionClick();
    setState(() {
      _emailController.text = 'admin@campus.edu';
      _passwordController.text = 'admin123';
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.text;
    final p = context.palette;
    final auth = context.watch<AuthProvider>();
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    // One-time soft pink pulse on primary button when it lands (0.86 -> 1.00)
    final pulseAnim = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.86, 1.0, curve: Curves.easeInOut),
    );

    return Scaffold(
      backgroundColor: AppColors.navyDeep,
      body: GestureDetector(
        key: const Key('signin_skip_tap_surface'),
        behavior: HitTestBehavior.translucent,
        onTap: _skipEntrance,
        child: Stack(
          children: [
            // Slowly drifting very soft pink radial glow on navy background
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: reduceMotion
                      ? _buildGlowBlob(Offset.zero)
                      : AnimatedBuilder(
                          animation: _glowDriftController,
                          builder: (context, _) {
                            final angle =
                                _glowDriftController.value * math.pi * 2;
                            final dx = math.sin(angle) * 28.0;
                            final dy = math.cos(angle) * 18.0;
                            return _buildGlowBlob(Offset(dx, dy));
                          },
                        ),
                ),
              ),
            ),

            // Main scrollable form column
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 430),
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 24,
                    ),
                    children: [
                      const SizedBox(height: 12),

                      // 1. Wordmark "UnLost." (letters stagger 60ms + bouncing pink dot)
                      Center(
                        child: AnimatedWordmark(
                          progress: _entranceController,
                          fontSize: 36,
                          color: AppColors.cream,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // 2. Headline reveals word by word (70ms stagger)
                      Center(
                        child: AnimatedText(
                          text: 'Find what matters on campus.',
                          mode: AnimatedTextMode.words,
                          progress: _entranceController,
                          startFraction: 0.24,
                          staggerFraction: 70.0 / 1400.0,
                          itemSpanFraction: 0.16,
                          risePx: 10.0,
                          style: t.h3.copyWith(color: AppColors.cream),
                        ),
                      ),
                      const SizedBox(height: 6),

                      // 3. Tagline fades in after headline
                      StaggeredReveal(
                        progress: _entranceController,
                        start: 0.46,
                        end: 0.64,
                        slideOffsetY: 6.0,
                        child: Center(
                          child: Text(
                            'Verified Campus Lost & Found Platform',
                            style: t.smallMuted.copyWith(
                              color: AppColors.mutedLight,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // 4. Form card slides up with staggered fields & buttons (80ms stagger)
                      StaggeredReveal(
                        progress: _entranceController,
                        start: 0.52,
                        end: 0.72,
                        slideOffsetY: 16.0,
                        child: SectionPanel(
                          title: 'Sign In',
                          subtitle: 'Enter your verified campus email',
                          revealIndex: 0,
                          margin: EdgeInsets.zero,
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                StaggeredReveal(
                                  progress: _entranceController,
                                  start: 0.58,
                                  end: 0.78,
                                  slideOffsetY: 12.0,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Text('Campus Email', style: t.bodyStrong),
                                      const SizedBox(height: 6),
                                      CustomTextField(
                                        controller: _emailController,
                                        hintText: 'student@campus.edu',
                                        keyboardType:
                                            TextInputType.emailAddress,
                                        prefixIcon: const Icon(
                                          CupertinoIcons.mail_solid,
                                          size: 18,
                                        ),
                                        validator: (val) {
                                          if (val == null ||
                                              val.trim().isEmpty) {
                                            return 'Email is required';
                                          }
                                          return null;
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),
                                StaggeredReveal(
                                  progress: _entranceController,
                                  start: 0.64,
                                  end: 0.84,
                                  slideOffsetY: 12.0,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Text('Password', style: t.bodyStrong),
                                      const SizedBox(height: 6),
                                      CustomTextField(
                                        controller: _passwordController,
                                        hintText: 'Enter password',
                                        obscureText: _obscurePassword,
                                        prefixIcon: const Icon(
                                          CupertinoIcons.lock_fill,
                                          size: 18,
                                        ),
                                        suffixIcon: IconButton(
                                          icon: Icon(
                                            _obscurePassword
                                                ? CupertinoIcons.eye_slash
                                                : CupertinoIcons.eye,
                                            size: 18,
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              _obscurePassword =
                                                  !_obscurePassword;
                                            });
                                          },
                                        ),
                                        validator: (val) {
                                          if (val == null ||
                                              val.trim().isEmpty) {
                                            return 'Password is required';
                                          }
                                          return null;
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 20),

                                // Primary button + one-time soft pink pulse on land
                                StaggeredReveal(
                                  progress: _entranceController,
                                  start: 0.70,
                                  end: 0.90,
                                  slideOffsetY: 12.0,
                                  child: RepaintBoundary(
                                    child: AnimatedBuilder(
                                      animation: pulseAnim,
                                      builder: (context, child) {
                                        final wave = reduceMotion
                                            ? 0.0
                                            : math.sin(pulseAnim.value * math.pi);
                                        return Container(
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(28),
                                            boxShadow: wave > 0.01
                                                ? [
                                                    BoxShadow(
                                                      color: AppColors.hotPink
                                                          .withValues(
                                                        alpha: 0.35 * wave,
                                                      ),
                                                      blurRadius: 18 * wave,
                                                      spreadRadius: 2 * wave,
                                                    ),
                                                  ]
                                                : const [],
                                          ),
                                          child: child,
                                        );
                                      },
                                      child: CustomButton(
                                        text: 'Sign In',
                                        variant: ButtonVariant.primary,
                                        isLoading: auth.isLoading,
                                        onPressed: _handleLogin,
                                      ),
                                    ),
                                  ),
                                ),

                                if (auth.errorMessage != null) ...[
                                  const SizedBox(height: 12),
                                  Text(
                                    auth.errorMessage!,
                                    style: t.smallError,
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                                const SizedBox(height: 16),

                                StaggeredReveal(
                                  progress: _entranceController,
                                  start: 0.76,
                                  end: 0.96,
                                  slideOffsetY: 10.0,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Row(
                                        children: [
                                          const Expanded(child: Divider()),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                            ),
                                            child: Text(
                                              'DEMO ACCOUNTS',
                                              style: t.captionDim,
                                            ),
                                          ),
                                          const Expanded(child: Divider()),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: CupertinoButton(
                                              color: p.secondaryBtnBg,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                vertical: 8,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              onPressed:
                                                  _fillStudentCredentials,
                                              child: Text(
                                                'Student',
                                                style: t.smallStrong.copyWith(
                                                  color: p.secondaryBtnFg,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: CupertinoButton(
                                              color: p.secondaryBtnBg,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                vertical: 8,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              onPressed: _fillAdminCredentials,
                                              child: Text(
                                                'Campus Admin',
                                                style: t.smallStrong.copyWith(
                                                  color: p.secondaryBtnFg,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 20),
                                      Wrap(
                                        alignment: WrapAlignment.center,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          Text(
                                            "Don't have an account? ",
                                            style: t.smallMuted,
                                          ),
                                          CupertinoButton(
                                            padding: EdgeInsets.zero,
                                            minimumSize: const Size(20, 20),
                                            onPressed: () {
                                              Navigator.push(
                                                context,
                                                FadeThroughRoute(
                                                  builder: (_) =>
                                                      const SignupScreen(),
                                                ),
                                              );
                                            },
                                            child: Text(
                                              'Sign Up',
                                              style: t.bodyStrong.copyWith(
                                                color: p.pinkText,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlowBlob(Offset offset) {
    return Transform.translate(
      offset: offset,
      child: Align(
        alignment: const Alignment(0.0, -0.75),
        child: Container(
          width: 320,
          height: 320,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                AppColors.hotPink.withValues(alpha: 0.16),
                AppColors.hotPink.withValues(alpha: 0.04),
                Colors.transparent,
              ],
              stops: const [0.0, 0.55, 1.0],
            ),
          ),
        ),
      ),
    );
  }
}
