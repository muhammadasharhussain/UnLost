// lib/ui/auth/splash_gate_screen.dart
//
// SPLASH GATE SCREEN — ORDERED MOBILE SECTIONS:
// 1. Centered brand wordmark and loading indicator

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_backdrop.dart';
import '../../core/widgets/unlost_wordmark.dart';
import '../../providers/auth_provider.dart';
import '../home/main_shell_screen.dart';
import 'login_screen.dart';

class SplashGateScreen extends StatefulWidget {
  const SplashGateScreen({super.key});

  @override
  State<SplashGateScreen> createState() => _SplashGateScreenState();
}

class _SplashGateScreenState extends State<SplashGateScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;

    final auth = context.read<AuthProvider>();
    if (auth.isLoggedIn) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainShellScreen()),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.text;

    return AppBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const UnlostWordmark(
                fontSize: 40,
                showIcon: true,
              ),
              const SizedBox(height: 12),
              Text(
                'Campus Lost & Found',
                style: t.smallMuted,
              ),
              const SizedBox(height: 24),
              const CupertinoActivityIndicator(
                color: AppColors.hotPink,
                radius: 12,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
