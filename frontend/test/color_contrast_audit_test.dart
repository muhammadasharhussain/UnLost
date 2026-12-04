// test/color_contrast_audit_test.dart
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:student_app/core/theme/app_colors.dart';
import 'package:student_app/core/theme/app_theme.dart';
import 'package:student_app/core/theme/theme_provider.dart';
import 'package:student_app/data/repositories/app_repository.dart';
import 'package:student_app/data/repositories/mock_app_repository.dart';
import 'package:student_app/data/repositories/seed_data.dart';
import 'package:student_app/features/help/coach_tour.dart';
import 'package:student_app/features/help/help_bot_engine.dart';
import 'package:student_app/features/help/help_bot_sheet.dart';
import 'package:student_app/providers/admin_provider.dart';
import 'package:student_app/providers/auth_provider.dart';
import 'package:student_app/providers/chat_provider.dart';
import 'package:student_app/providers/claims_provider.dart';
import 'package:student_app/providers/items_provider.dart';
import 'package:student_app/providers/reviews_provider.dart';
import 'package:student_app/ui/admin/admin_dashboard_screen.dart';
import 'package:student_app/ui/auth/login_screen.dart';
import 'package:student_app/ui/claims/claims_review_screen.dart';
import 'package:student_app/ui/home/main_shell_screen.dart';
import 'package:student_app/ui/items/item_detail_screen.dart';
import 'package:student_app/ui/items/post_found_screen.dart';

double _contrastRatio(Color fg, Color bg) {
  final effectiveFg = fg.a < 1.0 ? Color.alphaBlend(fg, bg) : fg;
  final l1 = effectiveFg.computeLuminance();
  final l2 = bg.computeLuminance();
  final bright = math.max(l1, l2);
  final dark = math.min(l1, l2);
  return (bright + 0.05) / (dark + 0.05);
}

String _hex(Color c) {
  final a = (c.a * 255).round().toRadixString(16).padLeft(2, '0');
  final r = (c.r * 255).round().toRadixString(16).padLeft(2, '0');
  final g = (c.g * 255).round().toRadixString(16).padLeft(2, '0');
  final b = (c.b * 255).round().toRadixString(16).padLeft(2, '0');
  return '#$a$r$g$b'.toUpperCase();
}

/// Walks up the ancestor Element tree to determine the effective opaque
/// background color behind [element] by compositing translucent fills over
/// the nearest opaque ancestor fill (falling back to scaffoldBackgroundColor).
Color _effectiveBackground(Element element, Color fallbackBg) {
  final fills = <Color>[];
  element.visitAncestorElements((ancestor) {
    final w = ancestor.widget;
    Color? c;
    if (w is ColoredBox) {
      c = w.color;
    } else if (w is DecoratedBox) {
      final dec = w.decoration;
      if (dec is BoxDecoration && dec.color != null) {
        c = dec.color;
      }
    } else if (w is Material) {
      if (w.type != MaterialType.transparency && w.color != null) {
        c = w.color;
      }
    } else if (w is Scaffold) {
      c = w.backgroundColor ?? Theme.of(ancestor).scaffoldBackgroundColor;
    }

    if (c != null && c.a > 0.0) {
      fills.add(c);
      if (c.a >= 0.999) {
        return false; // Found opaque base
      }
    }
    return true;
  });

  Color result = fallbackBg;
  for (int i = fills.length - 1; i >= 0; i--) {
    result = Color.alphaBlend(fills[i], result);
  }
  return result;
}

/// Returns true if [element] is inside an Offstage or zero-opacity ancestor.
bool _isHidden(Element element) {
  bool hidden = false;
  element.visitAncestorElements((ancestor) {
    final w = ancestor.widget;
    if (w is Offstage && w.offstage) {
      hidden = true;
      return false;
    }
    if (w is Opacity && w.opacity < 0.05) {
      hidden = true;
      return false;
    }
    if (w is FadeTransition && w.opacity.value < 0.05) {
      hidden = true;
      return false;
    }
    return true;
  });
  return hidden;
}

class _AuditViolation {
  final String screen;
  final String theme;
  final String widgetDesc;
  final Color fg;
  final Color bg;
  final double ratio;
  final double requiredRatio;

  _AuditViolation({
    required this.screen,
    required this.theme,
    required this.widgetDesc,
    required this.fg,
    required this.bg,
    required this.ratio,
    required this.requiredRatio,
  });

  @override
  String toString() =>
      '[$screen | $theme] $widgetDesc -> fg=${_hex(fg)} on bg=${_hex(bg)} '
      '(ratio ${ratio.toStringAsFixed(2)}:1 < required ${requiredRatio.toStringAsFixed(1)}:1)';
}

List<_AuditViolation> _auditTree(
  WidgetTester tester, {
  required String screenName,
  required ThemeMode themeMode,
}) {
  final isDark = themeMode == ThemeMode.dark;
  final themeLabel = isDark ? 'dark' : 'light';
  final fallbackBg = isDark ? AppColors.navyDeep : AppColors.cream;
  final violations = <_AuditViolation>[];

  // 1. Check that no full-screen Scaffold background is white in dark mode
  if (isDark) {
    for (final el in find.byType(Scaffold).evaluate()) {
      if (_isHidden(el)) continue;
      final scaffold = el.widget as Scaffold;
      final bg = scaffold.backgroundColor ?? Theme.of(el).scaffoldBackgroundColor;
      if (bg.a > 0.5 && bg.computeLuminance() > 0.85) {
        violations.add(_AuditViolation(
          screen: screenName,
          theme: themeLabel,
          widgetDesc: 'Scaffold full-screen background is light/white in dark mode',
          fg: bg,
          bg: AppColors.navyDeep,
          ratio: 1.0,
          requiredRatio: 4.5,
        ));
      }
    }
  }

  // 2. Audit every visible Text widget (contrast + no raw enum strings)
  const rawEnums = [
    'passed_to_finder',
    'awaiting_admin',
    'handover_pending',
    'pending_review',
    'claim_pending',
    'rejected_fake',
  ];
  for (final el in find.byType(Text).evaluate()) {
    if (_isHidden(el)) continue;
    final textWidget = el.widget as Text;
    final content = textWidget.data ?? textWidget.textSpan?.toPlainText() ?? '';
    if (content.trim().isEmpty) continue;

    final lower = content.toLowerCase();
    for (final raw in rawEnums) {
      if (lower.contains(raw)) {
        violations.add(_AuditViolation(
          screen: screenName,
          theme: themeLabel,
          widgetDesc: 'Raw enum "$raw" leaked in Text("$content")',
          fg: AppColors.error,
          bg: fallbackBg,
          ratio: 1.0,
          requiredRatio: 4.5,
        ));
      }
    }

    final defaultStyle = DefaultTextStyle.of(el).style;
    final effectiveStyle = defaultStyle.merge(textWidget.style);
    final fg = effectiveStyle.color ?? (isDark ? AppColors.cream : AppColors.navy);
    if (fg.a < 0.05) continue;

    final bg = _effectiveBackground(el, fallbackBg);
    final fontSize = effectiveStyle.fontSize ?? 14.0;
    final weight = effectiveStyle.fontWeight ?? FontWeight.w400;
    final isLarge = fontSize >= 18.0 || (fontSize >= 14.0 && weight.value >= FontWeight.w700.value);
    final minRatio = isLarge ? 3.0 : 4.5;

    final ratio = _contrastRatio(fg, bg);
    if (fg.toARGB32() == bg.toARGB32() || ratio < minRatio) {
      final snippet = content.length > 36 ? '${content.substring(0, 36)}...' : content;
      violations.add(_AuditViolation(
        screen: screenName,
        theme: themeLabel,
        widgetDesc: 'Text("$snippet", ${fontSize.toStringAsFixed(0)}px)',
        fg: fg,
        bg: bg,
        ratio: ratio,
        requiredRatio: minRatio,
      ));
    }
  }

  // 3. Audit every visible Icon widget
  for (final el in find.byType(Icon).evaluate()) {
    if (_isHidden(el)) continue;
    final iconWidget = el.widget as Icon;
    final iconTheme = IconTheme.of(el);
    final fg = iconWidget.color ?? iconTheme.color ?? (isDark ? AppColors.cream : AppColors.navy);
    if (fg.a < 0.05) continue;

    final bg = _effectiveBackground(el, fallbackBg);
    final ratio = _contrastRatio(fg, bg);
    if (fg.toARGB32() == bg.toARGB32() || ratio < 3.0) {
      violations.add(_AuditViolation(
        screen: screenName,
        theme: themeLabel,
        widgetDesc: 'Icon(${iconWidget.icon})',
        fg: fg,
        bg: bg,
        ratio: ratio,
        requiredRatio: 3.0,
      ));
    }
  }

  return violations;
}

Future<void> _saveScreenshot(
  WidgetTester tester,
  GlobalKey boundaryKey,
  String screenName,
  ThemeMode themeMode,
) async {
  final themeLabel = themeMode == ThemeMode.dark ? 'dark' : 'light';
  await tester.runAsync(() async {
    final boundary = boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return;
    final image = await boundary.toImage(pixelRatio: 1.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) return;
    final file = File('test/audit/${screenName}_$themeLabel.png');
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(byteData.buffer.asUint8List());
  });
}

void main() {
  group('Token Pair Table WCAG 2.1 Audit', () {
    test('All light mode token pairs pass contrast requirements', () {
      final failures = <String>[];
      for (final pair in AppColors.lightTokenPairs) {
        final ratio = _contrastRatio(pair.foreground, pair.background);
        if (pair.foreground.toARGB32() == pair.background.toARGB32() ||
            ratio < pair.minRatio) {
          failures.add(
            '${pair.name}: fg=${_hex(pair.foreground)} bg=${_hex(pair.background)} '
            'ratio=${ratio.toStringAsFixed(2)}:1 < ${pair.minRatio}:1',
          );
        }
      }
      expect(failures, isEmpty, reason: failures.join('\n'));
    });

    test('All dark mode token pairs pass contrast requirements', () {
      final failures = <String>[];
      for (final pair in AppColors.darkTokenPairs) {
        final ratio = _contrastRatio(pair.foreground, pair.background);
        if (pair.foreground.toARGB32() == pair.background.toARGB32() ||
            ratio < pair.minRatio) {
          failures.add(
            '${pair.name}: fg=${_hex(pair.foreground)} bg=${_hex(pair.background)} '
            'ratio=${ratio.toStringAsFixed(2)}:1 < ${pair.minRatio}:1',
          );
        }
      }
      expect(failures, isEmpty, reason: failures.join('\n'));
    });
  });

  group('Full App Screen Contrast Audit & 390px Golden Screenshots', () {
    Future<void> auditScreen(
      WidgetTester tester, {
      required String name,
      required ThemeMode themeMode,
      required Widget Function(MockAppRepository repo) builder,
      bool loginAsAdmin = false,
      Future<void> Function(WidgetTester)? afterPump,
    }) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final mockRepo = MockAppRepository(delayEnabled: false);
      final authProvider = AuthProvider(mockRepo);
      if (loginAsAdmin) {
        await authProvider.login('admin@campus.edu', 'admin');
      }
      final itemsProvider = ItemsProvider(mockRepo);
      final claimsProvider = ClaimsProvider(mockRepo);
      final chatProvider = ChatProvider(mockRepo);
      final adminProvider = AdminProvider(mockRepo);
      final reviewsProvider = ReviewsProvider(mockRepo);

      await itemsProvider.loadItems();
      await itemsProvider.loadMyItems();
      await claimsProvider.loadMyClaims();
      if (loginAsAdmin) {
        await adminProvider.loadAdminData();
      }

      final boundaryKey = GlobalKey();

      await tester.pumpWidget(
        RepaintBoundary(
          key: boundaryKey,
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(390, 844),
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
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light(),
                darkTheme: AppTheme.dark(),
                themeMode: themeMode,
                home: builder(mockRepo),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      if (afterPump != null) {
        await afterPump(tester);
        await tester.pump(const Duration(milliseconds: 400));
      }

      await _saveScreenshot(tester, boundaryKey, name, themeMode);

      final violations = _auditTree(
        tester,
        screenName: name,
        themeMode: themeMode,
      );
      expect(
        violations,
        isEmpty,
        reason: 'Contrast violations on $name (${themeMode.name}):\n${violations.join('\n')}',
      );
    }

    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('home (${mode.name})', (tester) async {
        await auditScreen(
          tester,
          name: 'home',
          themeMode: mode,
          builder: (_) => const MainShellScreen(initialTabId: 'home'),
        );
      });

      testWidgets('search (${mode.name})', (tester) async {
        await auditScreen(
          tester,
          name: 'search',
          themeMode: mode,
          builder: (_) => const MainShellScreen(initialTabId: 'search'),
        );
      });

      testWidgets('item_detail (${mode.name})', (tester) async {
        await auditScreen(
          tester,
          name: 'item_detail',
          themeMode: mode,
          builder: (_) => ItemDetailScreen(itemId: SeedData.initialItems.first.id),
        );
      });

      testWidgets('claims_review (${mode.name})', (tester) async {
        final itemWithClaim = SeedData.initialClaims.first.itemId;
        await auditScreen(
          tester,
          name: 'claims_review',
          themeMode: mode,
          builder: (_) => ClaimsReviewScreen(itemId: itemWithClaim),
        );
      });

      testWidgets('activity (${mode.name})', (tester) async {
        await auditScreen(
          tester,
          name: 'activity',
          themeMode: mode,
          builder: (_) => const MainShellScreen(initialTabId: 'activity'),
        );
      });

      testWidgets('profile (${mode.name})', (tester) async {
        await auditScreen(
          tester,
          name: 'profile',
          themeMode: mode,
          builder: (_) => const MainShellScreen(initialTabId: 'profile'),
        );
      });

      testWidgets('admin (${mode.name})', (tester) async {
        await auditScreen(
          tester,
          name: 'admin',
          themeMode: mode,
          loginAsAdmin: true,
          builder: (_) => const AdminDashboardScreen(isEmbedded: false),
        );
      });

      testWidgets('sign_in (${mode.name})', (tester) async {
        await auditScreen(
          tester,
          name: 'sign_in',
          themeMode: mode,
          builder: (_) => const LoginScreen(),
        );
      });

      testWidgets('post_flow (${mode.name})', (tester) async {
        await auditScreen(
          tester,
          name: 'post_flow',
          themeMode: mode,
          builder: (_) => const PostFoundScreen(),
        );
      });

      testWidgets('help_sheet (${mode.name})', (tester) async {
        await auditScreen(
          tester,
          name: 'help_sheet',
          themeMode: mode,
          builder: (_) => Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: HelpBotSheet(
                contextData: HelpContext(
                  role: 'student',
                  currentScreen: 'home',
                ),
              ),
            ),
          ),
        );
      });

      testWidgets('tour_overlay (${mode.name})', (tester) async {
        await auditScreen(
          tester,
          name: 'tour_overlay',
          themeMode: mode,
          builder: (_) => const MainShellScreen(initialTabId: 'home'),
          afterPump: (t) async {
            final ctx = t.element(find.byType(MainShellScreen));
            TourController.start(ctx, isAdmin: false);
          },
        );
      });
    }
  });
}
