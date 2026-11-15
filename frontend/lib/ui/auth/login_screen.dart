// lib/ui/auth/login_screen.dart
//
// LOGIN SCREEN — ORDERED MOBILE SECTIONS:
// 1. Brand Wordmark & Tagline
// 2. Login Form & Demo Quick-Fill Buttons

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/section_panel.dart';
import '../../core/widgets/unlost_wordmark.dart';
import '../../providers/auth_provider.dart';
import '../home/main_shell_screen.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController(text: 'terry@campus.edu');
  final _passwordController = TextEditingController(text: 'student123');
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    HapticFeedback.mediumImpact();
    final auth = context.read<AuthProvider>();
    final success = await auth.login(
      _emailController.text.trim(),
      _passwordController.text.trim(),
    );

    if (success && mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainShellScreen()),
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
    final isDark = context.isDarkMode;
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              children: [
                const SizedBox(height: 16),
                const Center(
                  child: UnlostWordmark(
                    fontSize: 34,
                    showIcon: true,
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    'Campus Lost & Found Platform',
                    style: t.smallMuted,
                  ),
                ),
                const SizedBox(height: 24),

                // ── SECTION: LOGIN CREDENTIALS ──────────────────────────────
                SectionPanel(
                  title: 'Sign In',
                  subtitle: 'Enter your verified campus email',
                  revealIndex: 0,
                  margin: EdgeInsets.zero,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Campus Email', style: t.bodyStrong),
                        const SizedBox(height: 6),
                        CustomTextField(
                          controller: _emailController,
                          hintText: 'student@campus.edu',
                          keyboardType: TextInputType.emailAddress,
                          prefixIcon: const Icon(CupertinoIcons.mail_solid, size: 18),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Email is required';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        Text('Password', style: t.bodyStrong),
                        const SizedBox(height: 6),
                        CustomTextField(
                          controller: _passwordController,
                          hintText: 'Enter password',
                          obscureText: _obscurePassword,
                          prefixIcon: const Icon(CupertinoIcons.lock_fill, size: 18),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? CupertinoIcons.eye_slash
                                  : CupertinoIcons.eye,
                              size: 18,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Password is required';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        CustomButton(
                          text: 'Sign In',
                          variant: ButtonVariant.primary,
                          isLoading: auth.isLoading,
                          onPressed: _handleLogin,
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
                        Row(
                          children: [
                            const Expanded(child: Divider()),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              child: Text('DEMO ACCOUNTS', style: t.captionDim),
                            ),
                            const Expanded(child: Divider()),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: CupertinoButton(
                                color: isDark
                                    ? AppColors.navyRaised
                                    : AppColors.creamRow,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                borderRadius: BorderRadius.circular(12),
                                onPressed: _fillStudentCredentials,
                                child: Text('Student', style: t.captionDim),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: CupertinoButton(
                                color: isDark
                                    ? AppColors.navyRaised
                                    : AppColors.creamRow,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                borderRadius: BorderRadius.circular(12),
                                onPressed: _fillAdminCredentials,
                                child: Text('Campus Admin',
                                    style: t.captionDim),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text("Don't have an account? ",
                                style: t.smallMuted),
                            CupertinoButton(
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(20, 20),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const SignupScreen()),
                                );
                              },
                              child: Text(
                                'Sign Up',
                                style: t.bodyStrong.copyWith(
                                  color: isDark
                                      ? AppColors.mint
                                      : AppColors.mintInk,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
