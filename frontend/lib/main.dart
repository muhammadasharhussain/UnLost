// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'core/theme/web_theme_sync.dart';
import 'data/repositories/app_repository.dart';
import 'data/repositories/mock_app_repository.dart';
import 'providers/admin_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/claims_provider.dart';
import 'providers/items_provider.dart';
import 'providers/reviews_provider.dart';
import 'ui/auth/splash_gate_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Instantiate the mock data repository holding the in-memory seed dataset.
  // In the future, this is the single seam where HttpAppRepository will be plugged in.
  final appRepository = MockAppRepository();

  runApp(
    MultiProvider(
      providers: [
        // App Repository Contract (Data layer)
        Provider<AppRepository>.value(value: appRepository),

        // Global Theme State
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) => ThemeProvider(),
        ),

        // Core Domain Providers
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(appRepository),
        ),
        ChangeNotifierProvider<ItemsProvider>(
          create: (_) => ItemsProvider(appRepository),
        ),
        ChangeNotifierProvider<ClaimsProvider>(
          create: (_) => ClaimsProvider(appRepository),
        ),
        ChangeNotifierProvider<ChatProvider>(
          create: (_) => ChatProvider(appRepository),
        ),
        ChangeNotifierProvider<AdminProvider>(
          create: (_) => AdminProvider(appRepository),
        ),
        ChangeNotifierProvider<ReviewsProvider>(
          create: (_) => ReviewsProvider(appRepository),
        ),
      ],
      child: const UnlostApp(),
    ),
  );
}

class UnlostApp extends StatelessWidget {
  const UnlostApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    syncPlatformThemeChrome(themeProvider.isDarkMode);

    return MaterialApp(
      title: 'UnLost',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeProvider.themeMode,
      builder: (context, child) {
        if (child == null) return const SizedBox.shrink();

        final mediaQuery = MediaQuery.of(context);
        final screenWidth = mediaQuery.size.width;
        final isWide = screenWidth > 430.0;
        final isDark = themeProvider.isDarkMode;

        // On real phones (width <= 430), no frame, no outer margin, no rounded corners.
        // On wider screens (width > 430), cap at 430px, center with soft shadow,
        // and override MediaQuery size.width to min(window width, 430).
        final constrainedWidth = screenWidth > 430.0 ? 430.0 : screenWidth;
        final modifiedMediaQuery = mediaQuery.copyWith(
          size: Size(constrainedWidth, mediaQuery.size.height),
        );

        final framedContent = MediaQuery(
          data: modifiedMediaQuery,
          child: child,
        );

        if (!isWide) {
          return framedContent;
        }

        return Container(
          color: isDark ? AppColors.navyDeep : AppColors.cream,
          child: Center(
            child: Container(
              key: const Key('global_app_phone_frame'),
              constraints: const BoxConstraints(maxWidth: 430.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28.0),
                boxShadow: [
                  BoxShadow(
                    color: (isDark ? UnlostPalette.dark : UnlostPalette.light).shadow,
                    blurRadius: 36,
                    spreadRadius: 2,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28.0),
                clipBehavior: Clip.antiAlias,
                child: framedContent,
              ),
            ),
          ),
        );
      },
      home: const SplashGateScreen(),
    );
  }
}
