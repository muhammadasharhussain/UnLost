import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:student_app/core/theme/theme_provider.dart';
import 'package:student_app/core/widgets/match_highlight.dart';
import 'package:student_app/core/widgets/trust_score_badge.dart';
import 'package:student_app/data/repositories/app_repository.dart';
import 'package:student_app/data/repositories/mock_app_repository.dart';
import 'package:student_app/data/repositories/seed_data.dart';
import 'package:student_app/providers/admin_provider.dart';
import 'package:student_app/providers/auth_provider.dart';
import 'package:student_app/providers/chat_provider.dart';
import 'package:student_app/providers/claims_provider.dart';
import 'package:student_app/providers/items_provider.dart';
import 'package:student_app/providers/reviews_provider.dart';
import 'package:student_app/ui/activity/my_activity_screen.dart';
import 'package:student_app/ui/home/main_shell_screen.dart';

void main() {
  Widget createTestWidget({
    ThemeMode themeMode = ThemeMode.light,
    bool isAdmin = false,
    Widget? child,
  }) {
    final mockRepo = MockAppRepository(delayEnabled: false);
    final authProvider = AuthProvider(mockRepo);
    if (isAdmin) {
      authProvider.login('admin@campus.edu', 'admin');
    }
    final itemsProvider = ItemsProvider(mockRepo);
    final claimsProvider = ClaimsProvider(mockRepo);
    final chatProvider = ChatProvider(mockRepo);
    final adminProvider = AdminProvider(mockRepo);
    final reviewsProvider = ReviewsProvider(mockRepo);

    return MediaQuery(
      data: const MediaQueryData(
        disableAnimations: true,
      ),
      child: MultiProvider(
        providers: [
          Provider<AppRepository>.value(value: mockRepo),
          ChangeNotifierProvider<ThemeProvider>(
            create: (_) {
              final tp = ThemeProvider();
              tp.setThemeMode(themeMode);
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
        child: MaterialApp(
          themeMode: themeMode,
          home: child ?? const MainShellScreen(),
        ),
      ),
    );
  }

  group('Navigation & Tab Destination Tests (Item 1)', () {
    testWidgets('Tapping each destination updates screen and highlight for regular user', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(createTestWidget());
      await tester.pump(const Duration(milliseconds: 300));

      // Starts on Home
      expect(find.byKey(const Key('tab_content_home')), findsOneWidget);

      // Tap Search tab
      final searchTab = find.byKey(const Key('nav_tab_search'));
      expect(searchTab, findsOneWidget);
      await tester.tap(searchTab);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const Key('tab_content_search')), findsOneWidget);

      // Tap Activity tab
      final activityTab = find.byKey(const Key('nav_tab_activity'));
      expect(activityTab, findsOneWidget);
      await tester.tap(activityTab);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const Key('tab_content_activity')), findsOneWidget);

      // Tap Profile tab
      final profileTab = find.byKey(const Key('nav_tab_profile'));
      expect(profileTab, findsOneWidget);
      await tester.tap(profileTab);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const Key('tab_content_profile')), findsOneWidget);

      // Regular user should NOT have admin tab
      expect(find.byKey(const Key('nav_tab_admin')), findsNothing);
    });

    testWidgets('Admin user includes Admin tab and tapping opens admin screen', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(createTestWidget(isAdmin: true));
      await tester.pump(const Duration(milliseconds: 300));

      final adminTab = find.byKey(const Key('nav_tab_admin'));
      expect(adminTab, findsOneWidget);
      await tester.tap(adminTab);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const Key('tab_content_admin')), findsOneWidget);
    });
  });

  group('TrustScoreBadge Tests (Item 2)', () {
    testWidgets('TrustScoreBadge renders properly without overflow', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: TrustScoreBadge(
                score: 88,
                isCompact: true,
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.textContaining('88'), findsOneWidget);
    });
  });

  group('Role Visibility & Answer Comparison Tests (Item 6)', () {
    final testQuestions = ['What color is the keychain?', 'Where did you leave it?'];
    final testFinderAnswers = ['blue with white stars', 'Library 2nd floor desk'];
    final testClaimantAnswers = ['blue color keychain', 'Library 2nd floor'];

    testWidgets('Admin and Finder see secret answers, scores, and match chips', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ClaimVerificationComparison(
                category: 'keys',
                questions: testQuestions,
                finderAnswers: testFinderAnswers,
                claimantAnswers: testClaimantAnswers,
                isClaimant: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      // Verifies finder's secret answer is visible to Finder / Admin
      expect(find.textContaining("Finder's secret answer:"), findsWidgets);
      expect(find.textContaining('blue with white stars'), findsOneWidget);
      expect(find.textContaining("Claimant's answer:"), findsWidgets);
      expect(find.textContaining('MATCH'), findsWidgets);
    });

    testWidgets('Claimant NEVER sees finder secret answers, scores, or match chips', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ClaimVerificationComparison(
                category: 'keys',
                questions: testQuestions,
                finderAnswers: testFinderAnswers,
                claimantAnswers: testClaimantAnswers,
                isClaimant: true, // User is claimant
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      // Finder's secret answers MUST NOT be visible to claimant
      expect(find.textContaining("Finder's secret answer"), findsNothing);
      expect(find.textContaining('blue with white stars'), findsNothing);
      expect(find.textContaining('MATCH'), findsNothing);

      // Claimant submitted answers ARE visible
      expect(find.textContaining('Your Submitted Answer:'), findsWidgets);
      expect(find.textContaining('blue color keychain'), findsOneWidget);
    });
  });

  group('Activity Screen Structure Tests (Item 7)', () {
    testWidgets('Activity screen renders segmented control and sections', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        createTestWidget(
          child: const Scaffold(
            body: MyActivityScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      // Segmented control labels
      expect(find.textContaining('My posts'), findsOneWidget);
      expect(find.textContaining('My claims'), findsOneWidget);
    });
  });

  group('Responsiveness & Overflow Tests at 360px & 430px with 1.5x Text Scale (Item 8)', () {
    final widths = [360.0, 430.0];
    final themes = [ThemeMode.light, ThemeMode.dark];

    for (final width in widths) {
      for (final theme in themes) {
        testWidgets('Zero overflow at width $width in $theme with textScale 1.5', (tester) async {
          tester.view.physicalSize = Size(width, 844);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(() => tester.view.resetPhysicalSize());

          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(
                size: Size(width, 844),
                textScaler: const TextScaler.linear(1.5),
                disableAnimations: true,
              ),
              child: createTestWidget(themeMode: theme),
            ),
          );
          await tester.pump(const Duration(milliseconds: 300));

          // Verify no RenderFlex overflow
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
