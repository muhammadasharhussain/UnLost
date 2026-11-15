// lib/ui/home/main_shell_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/widgets/app_shell.dart';
import '../../providers/auth_provider.dart';
import '../activity/my_activity_screen.dart';
import '../admin/admin_dashboard_screen.dart';
import '../profile/profile_screen.dart';
import 'browse_feed_screen.dart';

/// Main mobile application shell:
/// - Tab 0: Home (BrowseFeedScreen)
/// - Tab 1: Activity (MyActivityScreen) or Admin (AdminDashboardScreen)
/// - Tab 2: Profile (ProfileScreen)
/// Transitions: Tab switch = fade-through with 16px slide, 250ms
class MainShellScreen extends StatefulWidget {
  final int initialIndex;

  const MainShellScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen>
    with SingleTickerProviderStateMixin {
  late int _currentIndex;
  String? _lastRole;
  late final AnimationController _tabController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _tabController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
      value: 1.0,
    );
    final curved = CurvedAnimation(
      parent: _tabController,
      curve: Curves.easeOutCubic,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(curved);
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.04), // 16px relative slide
      end: Offset.zero,
    ).animate(curved);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _selectTab(int newIndex) {
    if (newIndex == _currentIndex) return;
    setState(() {
      _currentIndex = newIndex;
    });
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      _tabController.value = 1.0;
    } else {
      _tabController.forward(from: 0.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final currentRole = auth.currentUser?.role ?? 'student';
    final isAdmin = auth.currentUser?.isAdmin == true;
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    if (_lastRole != null && _lastRole != currentRole) {
      _currentIndex = 0;
    }
    _lastRole = currentRole;

    final List<Widget> screens = isAdmin
        ? const [
            BrowseFeedScreen(key: ValueKey('admin_browse_screen')),
            AdminDashboardScreen(
              key: ValueKey('admin_review_screen'),
              isEmbedded: true,
            ),
            ProfileScreen(key: ValueKey('admin_profile_screen')),
          ]
        : const [
            BrowseFeedScreen(key: ValueKey('student_browse_screen')),
            MyActivityScreen(key: ValueKey('student_activity_screen')),
            ProfileScreen(key: ValueKey('student_profile_screen')),
          ];

    final selected = _currentIndex.clamp(0, screens.length - 1);

    final stack = IndexedStack(
      index: selected,
      children: screens,
    );

    return AppShell(
      selectedIndex: selected,
      onSelect: _selectTab,
      child: reduceMotion
          ? stack
          : FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: stack,
              ),
            ),
    );
  }
}
