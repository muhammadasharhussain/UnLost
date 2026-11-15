// lib/ui/auth/signup_screen.dart
//
// SIGNUP SCREEN — ORDERED MOBILE SECTIONS:
// 1. Header: UnLost wordmark & registration info
// 2. Form: Full name, campus email, phone, and password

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

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignup() async {
    if (!_formKey.currentState!.validate()) return;

    HapticFeedback.mediumImpact();
    final auth = context.read<AuthProvider>();
    final success = await auth.register(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      password: _passwordController.text.trim(),
    );

    if (success && mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainShellScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.text;
    final isDark = context.isDarkMode;
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text('Create Account', style: t.h3),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(CupertinoIcons.arrow_left),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              children: [
                const SizedBox(height: 8),
                const Center(
                  child: UnlostWordmark(
                    fontSize: 28,
                    showIcon: true,
                  ),
                ),
                const SizedBox(height: 20),

                // ── SECTION: REGISTRATION FORM ──────────────────────────────
                SectionPanel(
                  title: 'Student Registration',
                  subtitle: 'Join campus verified lost and found',
                  revealIndex: 0,
                  margin: EdgeInsets.zero,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Full Name', style: t.bodyStrong),
                        const SizedBox(height: 6),
                        CustomTextField(
                          controller: _nameController,
                          hintText: 'Jane Doe',
                          prefixIcon: const Icon(CupertinoIcons.person_fill, size: 18),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Name is required';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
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
                        const SizedBox(height: 14),
                        Text('Phone Number', style: t.bodyStrong),
                        const SizedBox(height: 6),
                        CustomTextField(
                          controller: _phoneController,
                          hintText: '+1 555-0199',
                          keyboardType: TextInputType.phone,
                          prefixIcon: const Icon(CupertinoIcons.phone_fill, size: 18),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Phone is required';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        Text('Password', style: t.bodyStrong),
                        const SizedBox(height: 6),
                        CustomTextField(
                          controller: _passwordController,
                          hintText: 'Create password',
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
                            if (val == null || val.trim().length < 6) {
                              return 'At least 6 characters required';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        CustomButton(
                          text: 'Create Account',
                          variant: ButtonVariant.primary,
                          isLoading: auth.isLoading,
                          onPressed: _handleSignup,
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
                        Center(
                          child: CupertinoButton(
                            padding: EdgeInsets.zero,
                            onPressed: () => Navigator.pop(context),
                            child: Text(
                              'Already have an account? Sign In',
                              style: t.bodyStrong.copyWith(
                                color: isDark
                                    ? AppColors.mint
                                    : AppColors.mintInk,
                              ),
                            ),
                          ),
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
