import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:student_app/core/theme/app_colors.dart';
import 'package:student_app/core/theme/theme_provider.dart';
import 'package:student_app/data/repositories/app_repository.dart';
import 'package:student_app/data/repositories/mock_app_repository.dart';
import 'package:student_app/main.dart';
import 'package:student_app/providers/admin_provider.dart';
import 'package:student_app/providers/auth_provider.dart';
import 'package:student_app/providers/chat_provider.dart';
import 'package:student_app/providers/claims_provider.dart';
import 'package:student_app/providers/items_provider.dart';
import 'package:student_app/providers/reviews_provider.dart';

void main() {
  Widget createTestApp({
    ThemeMode themeMode = ThemeMode.light,
    Widget? home,
  }) {
    final mockRepo = MockAppRepository(delayEnabled: false);
    final authProvider = AuthProvider(mockRepo);
    final itemsProvider = ItemsProvider(mockRepo);
    final claimsProvider = ClaimsProvider(mockRepo);
    final chatProvider = ChatProvider(mockRepo);
    final adminProvider = AdminProvider(mockRepo);
    final reviewsProvider = ReviewsProvider(mockRepo);

    return MultiProvider(
      providers: [
        Provider<AppRepository>.value(value: mockRepo),
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) {
            final tp = ThemeProvider();
            if (themeMode == ThemeMode.dark) {
              tp.setThemeMode(ThemeMode.dark);
            } else {
              tp.setThemeMode(ThemeMode.light);
            }
            return tp;
          },
        ),
        ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
        ChangeNotifierProvider<ItemsProvider>.value(value: itemsProvider),
        ChangeNotifierProvider<ClaimsProvider>.value(value: claimsProvider),
        ChangeNotifierProvider<ChatProvider>.value(value: chatProvider),
        ChangeNotifierProvider<AdminProvider>.value(value: adminProvider),
        ChangeNotifierProvider<ReviewsProvider>.value(value: reviewsProvider),
      ],
      child: const UnlostApp(),
    );
  }

  group('Global App Phone Frame & Responsiveness Tests', () {
    testWidgets('Screen width <= 430px has no global phone frame wrapper',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(createTestApp());
      await tester.pump(const Duration(seconds: 1));

      expect(find.byKey(const Key('global_app_phone_frame')), findsNothing);
    });

    testWidgets('Screen width > 430px renders global phone frame in center with max width 430',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(createTestApp());
      await tester.pump(const Duration(seconds: 1));

      final frameFinder = find.byKey(const Key('global_app_phone_frame'));
      expect(frameFinder, findsOneWidget);

      final box = tester.renderObject<RenderBox>(frameFinder);
      expect(box.size.width, lessThanOrEqualTo(430.0 + 0.1));
    });

    testWidgets('2560px zoomed out desktop window keeps content within 430px column',
        (tester) async {
      tester.view.physicalSize = const Size(2560, 1440);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(createTestApp());
      await tester.pump(const Duration(seconds: 1));

      final frameFinder = find.byKey(const Key('global_app_phone_frame'));
      expect(frameFinder, findsOneWidget);

      final box = tester.renderObject<RenderBox>(frameFinder);
      expect(box.size.width, lessThanOrEqualTo(430.0 + 0.1));
    });
  });

  group('Colour Scheme and Contrast Verification Tests', () {
    test('Navy, Cream, and Hot Pink color tokens are defined correctly', () {
      expect(AppColors.navy, const Color(0xFF0B1B3F));
      expect(AppColors.navyDeep, const Color(0xFF07122B));
      expect(AppColors.navyRaised, const Color(0xFF162B5E));
      expect(AppColors.cream, const Color(0xFFF6EFE0));
      expect(AppColors.creamSurface, const Color(0xFFFFFBF2));
      expect(AppColors.creamRow, const Color(0xFFEFE6D2));
      expect(AppColors.creamBorder, const Color(0xFFE3D8BD));
      expect(AppColors.hotPink, const Color(0xFFFF3D8B));
      expect(AppColors.pinkInk, const Color(0xFFC4005F));
    });

    test('Luminance and contrast ratios meet 4.5:1 requirement', () {
      double relativeLuminance(Color c) {
        return c.computeLuminance();
      }

      double contrastRatio(Color c1, Color c2) {
        final l1 = relativeLuminance(c1);
        final l2 = relativeLuminance(c2);
        final lighter = l1 > l2 ? l1 : l2;
        final darker = l1 > l2 ? l2 : l1;
        return (lighter + 0.05) / (darker + 0.05);
      }

      // Navy text on cream background
      final navyOnCream = contrastRatio(AppColors.navy, AppColors.cream);
      expect(navyOnCream, greaterThanOrEqualTo(4.5));

      // Cream text on navy background
      final creamOnNavy = contrastRatio(AppColors.cream, AppColors.navy);
      expect(creamOnNavy, greaterThanOrEqualTo(4.5));

      // Pink ink text on cream surface
      final pinkInkOnCream = contrastRatio(AppColors.pinkInk, AppColors.creamSurface);
      expect(pinkInkOnCream, greaterThanOrEqualTo(4.5));

      // Text on navy-deep
      final creamOnNavyDeep = contrastRatio(AppColors.cream, AppColors.navyDeep);
      expect(creamOnNavyDeep, greaterThanOrEqualTo(4.5));
    });
  });
}
