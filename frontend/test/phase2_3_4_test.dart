// test/phase2_3_4_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:student_app/core/theme/app_theme.dart';
import 'package:student_app/core/theme/theme_provider.dart';
import 'package:student_app/core/utils/status_labels.dart';
import 'package:student_app/core/widgets/custom_button.dart';
import 'package:student_app/core/widgets/section_panel.dart';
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
import 'package:student_app/ui/admin/admin_dashboard_screen.dart';
import 'package:student_app/ui/auth/login_screen.dart';
import 'package:student_app/ui/claims/claims_review_screen.dart';
import 'package:student_app/ui/items/item_detail_screen.dart';

void main() {
  Widget wrapApp({
    required MockAppRepository repo,
    required AuthProvider auth,
    required ItemsProvider items,
    required ClaimsProvider claims,
    required AdminProvider admin,
    required Widget home,
    double width = 390,
    double textScale = 1.0,
    bool disableAnimations = true,
  }) {
    final chat = ChatProvider(repo);
    final reviews = ReviewsProvider(repo);

    return MediaQuery(
      data: MediaQueryData(
        size: Size(width, 844),
        textScaler: TextScaler.linear(textScale),
        disableAnimations: disableAnimations,
      ),
      child: MultiProvider(
        providers: [
          Provider<AppRepository>.value(value: repo),
          ChangeNotifierProvider<ThemeProvider>(create: (_) => ThemeProvider()),
          ChangeNotifierProvider<AuthProvider>.value(value: auth),
          ChangeNotifierProvider<ItemsProvider>.value(value: items),
          ChangeNotifierProvider<ClaimsProvider>.value(value: claims),
          ChangeNotifierProvider<ChatProvider>.value(value: chat),
          ChangeNotifierProvider<AdminProvider>.value(value: admin),
          ChangeNotifierProvider<ReviewsProvider>.value(value: reviews),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.light,
          home: home,
        ),
      ),
    );
  }

  /// Checks that every CustomButton inside a SectionPanel has its right edge
  /// inside the SectionPanel's bounds.
  void expectChildrenInsideSectionPanels(WidgetTester tester) {
    for (final panelEl in find.byType(SectionPanel).evaluate()) {
      final panelBox = panelEl.renderObject as RenderBox?;
      if (panelBox == null || !panelBox.hasSize) continue;
      final panelRect =
          panelBox.localToGlobal(Offset.zero) & panelBox.size;

      final buttons = find.descendant(
        of: find.byWidget(panelEl.widget),
        matching: find.byType(CustomButton),
      );
      for (final btnEl in buttons.evaluate()) {
        final btnBox = btnEl.renderObject as RenderBox?;
        if (btnBox == null || !btnBox.hasSize) continue;
        final btnRect = btnBox.localToGlobal(Offset.zero) & btnBox.size;
        expect(
          btnRect.right,
          lessThanOrEqualTo(panelRect.right + 1.0),
          reason:
              'Button extended past parent SectionPanel right edge (${btnRect.right} > ${panelRect.right})',
        );
      }
    }
  }

  group('Phase 2: Labels & Responsive Layout at 320, 360, 430 (textScale 1.5)', () {
    test('caseNumberLabel returns numeric Case #n or null when absent', () {
      final withoutNum = SeedData.initialItems.first;
      expect(caseNumberLabel(withoutNum), isNull);

      final withNum = withoutNum.copyWith(caseNumber: 42);
      expect(caseNumberLabel(withNum), 'Case #42');
      expect(claimCardTitle('Alex Chen'), 'Claim by Alex Chen');
    });

    for (final width in [320.0, 360.0, 430.0]) {
      testWidgets(
        'Zero overflow & buttons inside cards at ${width.toInt()}px @ 1.5x scale',
        (tester) async {
          tester.view.physicalSize = Size(width, 844);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(() => tester.view.resetPhysicalSize());

          final repo = MockAppRepository(delayEnabled: false);
          final auth = AuthProvider(repo);
          final items = ItemsProvider(repo);
          final claims = ClaimsProvider(repo);
          final admin = AdminProvider(repo);
          await items.loadItems();
          await items.loadMyItems();
          await claims.loadMyClaims();
          await admin.loadAdminData();

          final itemWithClaim = SeedData.initialClaims.first.itemId;

          // 1. Item Detail
          await tester.pumpWidget(wrapApp(
            repo: repo,
            auth: auth,
            items: items,
            claims: claims,
            admin: admin,
            width: width,
            textScale: 1.5,
            home: ItemDetailScreen(itemId: SeedData.initialItems.first.id),
          ));
          await tester.pump(const Duration(milliseconds: 300));
          expect(tester.takeException(), isNull);
          expectChildrenInsideSectionPanels(tester);
          expect(find.textContaining('Case #ITEM'), findsNothing);

          // 2. Claims Review
          await tester.pumpWidget(wrapApp(
            repo: repo,
            auth: auth,
            items: items,
            claims: claims,
            admin: admin,
            width: width,
            textScale: 1.5,
            home: ClaimsReviewScreen(itemId: itemWithClaim),
          ));
          await tester.pump(const Duration(milliseconds: 300));
          expect(tester.takeException(), isNull);
          expectChildrenInsideSectionPanels(tester);
          expect(find.textContaining('Claim #clai'), findsNothing);

          // 3. Admin Cards
          await tester.pumpWidget(wrapApp(
            repo: repo,
            auth: auth,
            items: items,
            claims: claims,
            admin: admin,
            width: width,
            textScale: 1.5,
            home: const AdminDashboardScreen(isEmbedded: false),
          ));
          await tester.pump(const Duration(milliseconds: 300));
          expect(tester.takeException(), isNull);
          expectChildrenInsideSectionPanels(tester);
          expect(find.textContaining('Claim #clai'), findsNothing);

          // 4. Activity
          await tester.pumpWidget(wrapApp(
            repo: repo,
            auth: auth,
            items: items,
            claims: claims,
            admin: admin,
            width: width,
            textScale: 1.5,
            home: const MyActivityScreen(),
          ));
          await tester.pump(const Duration(milliseconds: 300));
          expect(tester.takeException(), isNull);
          expectChildrenInsideSectionPanels(tester);
          expect(find.textContaining('Case #ITEM'), findsNothing);
          expect(find.textContaining('Claim #clai'), findsNothing);
        },
      );
    }
  });

  group('Phase 3: Claim Approve, Auto-Close, Pickup Code & Sticky CTA', () {
    testWidgets(
      'Approving Claim A closes Claim B, shows Enter pickup code on A, and validates OTP attempts',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        final repo = MockAppRepository(delayEnabled: false);
        final auth = AuthProvider(repo);
        final items = ItemsProvider(repo);
        final claims = ClaimsProvider(repo);
        final admin = AdminProvider(repo);

        // Terry (finder) creates a found item and admin approves it
        final foundItem = await repo.createItem(
          type: 'found',
          title: 'Silver Keyring',
          category: 'keys',
          description: 'Found near Library entrance',
          area: 'Main Library',
          dateTime: DateTime.now(),
          hiddenFields: const ['Red campus lanyard', '3 keys with star charm'],
        );
        await repo.approvePost(foundItem.id);

        // Claimant A (Sarah) submits claim A
        await repo.login(email: 'sarah@campus.edu', password: 'pw');
        final claimA = await repo.submitClaim(
          itemId: foundItem.id,
          answers: const ['Red campus lanyard', '3 keys with star charm'],
        );
        await repo.passClaim(claimA.id);

        // Claimant B (Alex) submits claim B
        await repo.login(email: 'alex@campus.edu', password: 'pw');
        final claimB = await repo.submitClaim(
          itemId: foundItem.id,
          answers: const ['Blue strap', '2 keys'],
        );
        await repo.passClaim(claimB.id);

        // Switch back to Terry (finder)
        await auth.login('terry@campus.edu', 'pw');
        await items.loadItems();
        await claims.loadClaimsForItem(foundItem.id);

        // Pump ClaimsReviewScreen: both claims show Approve initially
        await tester.pumpWidget(wrapApp(
          repo: repo,
          auth: auth,
          items: items,
          claims: claims,
          admin: admin,
          home: ClaimsReviewScreen(itemId: foundItem.id),
        ));
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Claim by Sarah Jenkins'), findsOneWidget);
        expect(find.text('Approve'), findsWidgets);

        // Scroll down to verify Claim B is also rendered as "Claim by Alex Chen"
        await tester.scrollUntilVisible(
          find.text('Claim by Alex Chen'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Claim by Alex Chen'), findsOneWidget);

        // Approve Claim A
        await claims.approveClaim(claimA.id);
        await tester.pump(const Duration(milliseconds: 300));

        // After approving A: no Approve buttons remain, B shows Closed message
        expect(find.text('Approve'), findsNothing);
        expect(find.text('Closed: another claim was approved'), findsWidgets);

        // Scroll back up to verify Claim A shows Enter pickup code
        await tester.scrollUntilVisible(
          find.text('Enter pickup code'),
          -300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Enter pickup code'), findsOneWidget);

        // Finder never sees OTP
        final finderView = await repo.getClaimsForItem(foundItem.id);
        expect(finderView.firstWhere((c) => c.id == claimA.id).handoverOtp, isNull);

        // Claimant A sees the 6-digit OTP in My Claims
        await repo.login(email: 'sarah@campus.edu', password: 'pw');
        final sarahClaims = await repo.getMyClaims();
        final otp = sarahClaims.firstWhere((c) => c.id == claimA.id).handoverOtp;
        expect(otp, isNotNull);
        expect(otp!.length, 6);

        // Switch back to Terry: wrong code fails with attempts left
        await repo.login(email: 'terry@campus.edu', password: 'pw');
        final wrongCode = otp == '000000' ? '111111' : '000000';
        expect(
          () => repo.confirmHandover(claimA.id, wrongCode),
          throwsA(predicate((e) => e.toString().contains('attempts left'))),
        );

        // Correct code resolves the claim and item
        final resolvedClaim = await repo.confirmHandover(claimA.id, otp);
        expect(resolvedClaim.status, 'resolved');
        final resolvedItem = await repo.getItemById(foundItem.id);
        expect(resolvedItem.status, 'resolved');
      },
    );

    testWidgets(
      'ItemDetailScreen sticky CTA transitions: Review N claim(s) -> Complete handover -> hidden when resolved',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        final repo = MockAppRepository(delayEnabled: false);
        final auth = AuthProvider(repo);
        final items = ItemsProvider(repo);
        final claims = ClaimsProvider(repo);
        final admin = AdminProvider(repo);

        final foundItem = await repo.createItem(
          type: 'found',
          title: 'Campus Calculator',
          category: 'electronics',
          description: 'Found in Engineering Hall',
          area: 'Engineering',
          dateTime: DateTime.now(),
          hiddenFields: const ['TI-84 Plus', 'Sticker on back'],
        );
        await repo.approvePost(foundItem.id);

        await repo.login(email: 'sarah@campus.edu', password: 'pw');
        final claim = await repo.submitClaim(
          itemId: foundItem.id,
          answers: const ['TI-84 Plus', 'Sticker on back'],
        );
        await repo.passClaim(claim.id);

        await auth.login('terry@campus.edu', 'pw');
        await items.loadItems();
        await claims.loadClaimsForItem(foundItem.id);

        // State 1: pending claims -> "Review 1 claim(s)"
        await tester.pumpWidget(wrapApp(
          repo: repo,
          auth: auth,
          items: items,
          claims: claims,
          admin: admin,
          home: ItemDetailScreen(itemId: foundItem.id),
        ));
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('Review 1 claim(s)'), findsOneWidget);

        // State 2: claim approved -> "Complete handover"
        await claims.approveClaim(claim.id);
        await items.loadItems();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('Complete handover'), findsOneWidget);

        // State 3: resolved -> sticky button hidden
        await repo.login(email: 'sarah@campus.edu', password: 'pw');
        final otp = (await repo.getMyClaims())
            .firstWhere((c) => c.id == claim.id)
            .handoverOtp!;
        await repo.login(email: 'terry@campus.edu', password: 'pw');
        await repo.confirmHandover(claim.id, otp);
        await items.loadItems();
        await items.loadMyItems();
        await claims.loadClaimsForItem(foundItem.id);

        await tester.pumpWidget(wrapApp(
          repo: repo,
          auth: auth,
          items: items,
          claims: claims,
          admin: admin,
          home: ItemDetailScreen(itemId: foundItem.id),
        ));
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('Complete handover'), findsNothing);
        expect(find.text('Review 1 claim(s)'), findsNothing);
      },
    );
  });

  group('Phase 4: Sign-In Staged Entrance Animation', () {
    testWidgets('Sign-in entrance plays cleanly and finishes within 2s', (tester) async {
      LoginScreen.resetEntranceForTest();
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockAppRepository(delayEnabled: false);
      final auth = AuthProvider(repo);
      final items = ItemsProvider(repo);
      final claims = ClaimsProvider(repo);
      final admin = AdminProvider(repo);

      await tester.pumpWidget(wrapApp(
        repo: repo,
        auth: auth,
        items: items,
        claims: claims,
        admin: admin,
        disableAnimations: false,
        home: const LoginScreen(),
      ));

      // Pump past 1.4s (< 2s)
      await tester.pump(const Duration(milliseconds: 1500));
      expect(tester.takeException(), isNull);
      expect(find.text('Sign In'), findsWidgets);
    });

    testWidgets('Tapping sign-in screen skips entrance immediately to final state', (tester) async {
      LoginScreen.resetEntranceForTest();
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockAppRepository(delayEnabled: false);
      final auth = AuthProvider(repo);
      final items = ItemsProvider(repo);
      final claims = ClaimsProvider(repo);
      final admin = AdminProvider(repo);

      await tester.pumpWidget(wrapApp(
        repo: repo,
        auth: auth,
        items: items,
        claims: claims,
        admin: admin,
        disableAnimations: false,
        home: const LoginScreen(),
      ));

      // Only 100ms in — tap anywhere to skip
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.byKey(const Key('signin_skip_tap_surface')), warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 50));

      // All Opacity widgets inside LoginScreen should now be at 1.0
      final opacities = tester.widgetList<Opacity>(find.byType(Opacity));
      for (final op in opacities) {
        expect(op.opacity, closeTo(1.0, 0.01));
      }
      expect(tester.takeException(), isNull);
    });
  });
}
