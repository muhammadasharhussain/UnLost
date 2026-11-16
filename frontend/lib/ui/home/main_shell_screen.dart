// lib/ui/home/main_shell_screen.dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/widgets/app_shell.dart';
import '../../features/help/coach_tour.dart';
import '../../providers/auth_provider.dart';
import '../activity/my_activity_screen.dart';
import '../admin/admin_dashboard_screen.dart';
import '../profile/profile_screen.dart';
import '../search/search_screen.dart';
import 'browse_feed_screen.dart';

class TabDestination {
  final String id;
  final String label;
  final IconData lineIcon;
  final IconData filledIcon;
  final Widget screen;
  final Key key;
  final GlobalKey? tourKey;

  const TabDestination({
    required this.id,
    required this.label,
    required this.lineIcon,
    required this.filledIcon,
    required this.screen,
    required this.key,
    this.tourKey,
  });
}

/// Main mobile application shell:
/// Drives both the bottom navigation bar and page stack using one ordered list of destinations.
/// The '+' Post button is an action only (opens Post flow, has no page index, does not alter tab selection).
class MainShellScreen extends StatefulWidget {
  final String initialTabId;

  const MainShellScreen({
    super.key,
    this.initialTabId = 'home',
  });

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen>
    with SingleTickerProviderStateMixin {
  late String _selectedTabId;
  late final AnimationController _tabController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _selectedTabId = widget.initialTabId;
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

  void _selectTab(String newTabId) {
    if (newTabId == _selectedTabId) return;
    setState(() {
      _selectedTabId = newTabId;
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
    final isAdmin = auth.currentUser?.isAdmin == true;
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    // Single unified list of destinations
    final destinations = <TabDestination>[
      TabDestination(
        id: 'home',
        label: 'Home',
        lineIcon: CupertinoIcons.home,
        filledIcon: CupertinoIcons.house_fill,
        screen: BrowseFeedScreen(
          key: const ValueKey('home_browse_screen'),
          onSearchTap: () => _selectTab('search'),
        ),
        key: const ValueKey('destination_home'),
      ),
      TabDestination(
        id: 'search',
        label: 'Search',
        lineIcon: CupertinoIcons.search,
        filledIcon: CupertinoIcons.search,
        screen: const SearchScreen(
          key: ValueKey('search_screen'),
          autoFocus: false,
        ),
        key: const ValueKey('destination_search'),
        tourKey: TourController.searchKey,
      ),
      TabDestination(
        id: 'activity',
        label: 'Activity',
        lineIcon: CupertinoIcons.bolt,
        filledIcon: CupertinoIcons.bolt_fill,
        screen: const MyActivityScreen(key: ValueKey('activity_screen')),
        key: const ValueKey('destination_activity'),
        tourKey: TourController.activityKey,
      ),
      if (isAdmin)
        const TabDestination(
          id: 'admin',
          label: 'Admin',
          lineIcon: CupertinoIcons.shield,
          filledIcon: CupertinoIcons.shield_fill,
          screen: AdminDashboardScreen(
            key: ValueKey('admin_dashboard_screen'),
            isEmbedded: true,
          ),
          key: ValueKey('destination_admin'),
        ),
      const TabDestination(
        id: 'profile',
        label: 'Profile',
        lineIcon: CupertinoIcons.person,
        filledIcon: CupertinoIcons.person_fill,
        screen: ProfileScreen(key: ValueKey('profile_screen')),
        key: ValueKey('destination_profile'),
      ),
    ];

    // Ensure valid selectedTabId
    final validIds = destinations.map((d) => d.id).toSet();
    final activeTabId = validIds.contains(_selectedTabId) ? _selectedTabId : 'home';
    final activeIndex = destinations.indexWhere((d) => d.id == activeTabId);

    final shellDestinations = destinations.map((d) {
      return NavDestinationItem(
        id: d.id,
        lineIcon: d.lineIcon,
        filledIcon: d.filledIcon,
        label: d.label,
        tourKey: d.tourKey,
      );
    }).toList();

    final stack = IndexedStack(
      index: activeIndex >= 0 ? activeIndex : 0,
      children: destinations.map((d) => KeyedSubtree(
        key: Key('tab_content_${d.id}'),
        child: d.screen,
      )).toList(),
    );

    return AppShell(
      selectedTabId: activeTabId,
      onSelectTab: _selectTab,
      destinations: shellDestinations,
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
