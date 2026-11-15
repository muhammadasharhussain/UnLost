// lib/core/widgets/app_shell.dart
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/theme_provider.dart';
import '../../features/help/coach_tour.dart';
import '../../features/help/help_bot_engine.dart';
import '../../features/help/help_bot_sheet.dart';
import '../../providers/auth_provider.dart';
import '../../ui/items/post_found_screen.dart';
import '../../ui/items/post_lost_screen.dart';

class NavDestinationItem {
  final IconData lineIcon;
  final IconData filledIcon;
  final String label;
  final GlobalKey? tourKey;

  const NavDestinationItem({
    required this.lineIcon,
    required this.filledIcon,
    required this.label,
    this.tourKey,
  });
}

/// Mobile Fintech App Frame (Phone layout only, 360-430px).
/// On wide desktop/web screens, shows one centered 430px column with soft shadow over #F2F3F5.
/// Floating rounded bottom navigation with 5 items:
/// Home, Search, centre black "+" Post button, Activity, Profile (or Admin for admins).
class AppShell extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final Widget child;
  final String? title;
  final List<Widget>? actions;
  final bool showBottomNav;

  const AppShell({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
    required this.child,
    this.title,
    this.actions,
    this.showBottomNav = true,
  });

  static void showPostChooser(BuildContext context) {
    HapticFeedback.mediumImpact();
    final isDark = context.isDarkMode;
    final p = context.palette;
    final t = context.text;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(color: p.hairline, width: 1.0),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.4)
                  : Colors.black.withValues(alpha: 0.1),
              blurRadius: 24,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.hairline,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text('Post to Campus', style: t.h2),
              const SizedBox(height: 4),
              Text(
                'Let the campus community know what you lost or found.',
                style: t.smallMuted,
              ),
              const SizedBox(height: 18),
              Material(
                color: isDark ? AppColors.darkRow : AppColors.rowBg,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    HapticFeedback.lightImpact();
                    Navigator.of(ctx).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const PostLostScreen()),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkSurface : AppColors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            CupertinoIcons.search,
                            color: AppColors.black,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('I lost something', style: t.bodyStrong),
                              const SizedBox(height: 2),
                              Text('Broadcast to finders across campus', style: t.smallMuted),
                            ],
                          ),
                        ),
                        Icon(CupertinoIcons.chevron_right, size: 16, color: p.textDim),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Material(
                color: isDark ? AppColors.darkRow : AppColors.rowBg,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    HapticFeedback.lightImpact();
                    Navigator.of(ctx).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const PostFoundScreen()),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: const BoxDecoration(
                            color: AppColors.lime,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            CupertinoIcons.hand_raised_fill,
                            color: AppColors.black,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('I found something', style: t.bodyStrong),
                              const SizedBox(height: 2),
                              Text('Keep it safe with private ownership verification', style: t.smallMuted),
                            ],
                          ),
                        ),
                        Icon(CupertinoIcons.chevron_right, size: 16, color: p.textDim),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isAdmin = auth.currentUser?.isAdmin == true;
    final isDark = context.isDarkMode;

    final destinations = <NavDestinationItem>[
      const NavDestinationItem(
        lineIcon: CupertinoIcons.home,
        filledIcon: CupertinoIcons.house_fill,
        label: 'Home',
      ),
      NavDestinationItem(
        lineIcon: CupertinoIcons.search,
        filledIcon: CupertinoIcons.search,
        label: 'Search',
        tourKey: TourController.searchKey,
      ),
      NavDestinationItem(
        lineIcon: CupertinoIcons.bolt,
        filledIcon: CupertinoIcons.bolt_fill,
        label: 'Activity',
        tourKey: TourController.activityKey,
      ),
      if (isAdmin)
        const NavDestinationItem(
          lineIcon: CupertinoIcons.shield,
          filledIcon: CupertinoIcons.shield_fill,
          label: 'Admin',
        )
      else
        const NavDestinationItem(
          lineIcon: CupertinoIcons.person,
          filledIcon: CupertinoIcons.person_fill,
          label: 'Profile',
        ),
    ];

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.greyBg,
      body: Stack(
        children: [
          Column(
            children: [
              _CompactBankAppBar(
                title: title,
                actions: actions,
              ),
              Expanded(child: child),
            ],
          ),
          if (showBottomNav)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _FloatingBottomBar(
                destinations: destinations,
                selectedIndex: selectedIndex,
                onSelect: (index) {
                  HapticFeedback.selectionClick();
                  onSelect(index);
                },
                onPostTap: () => showPostChooser(context),
              ),
            ),
        ],
      ),
    );
  }
}

class _CompactBankAppBar extends StatelessWidget {
  final String? title;
  final List<Widget>? actions;

  const _CompactBankAppBar({
    this.title,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.text;
    final p = context.palette;
    final isDark = context.isDarkMode;
    final canPop = Navigator.of(context).canPop();

    return Container(
      color: Colors.transparent,
      padding: EdgeInsets.only(
        top: math.max(MediaQuery.paddingOf(context).top, 8) + 4,
        bottom: 8,
        left: 16,
        right: 16,
      ),
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            if (canPop)
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  Navigator.of(context).maybePop();
                },
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: p.hairline),
                  ),
                  child: Icon(
                    CupertinoIcons.chevron_left,
                    size: 18,
                    color: p.text,
                  ),
                ),
              )
            else
              AppText.wordmark(size: 22, color: p.text),
            const SizedBox(width: 10),
            Expanded(
              child: title != null
                  ? Center(
                      child: Text(
                        title!,
                        style: t.h3,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            if (actions != null && actions!.isNotEmpty)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: actions!,
              )
            else ...[
              GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  context.read<ThemeProvider>().toggleTheme();
                },
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: p.hairline),
                  ),
                  child: Icon(
                    isDark ? CupertinoIcons.sun_max : CupertinoIcons.moon,
                    size: 16,
                    color: p.text,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                key: TourController.helpKey,
                onTap: () {
                  HapticFeedback.lightImpact();
                  HelpBotSheet.show(
                    context,
                    contextData: HelpContext(
                      role: 'student',
                      currentScreen: 'home',
                    ),
                  );
                },
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: p.hairline),
                  ),
                  child: Icon(
                    CupertinoIcons.question_circle,
                    size: 18,
                    color: p.text,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Floating white rounded navigation bar with 5 items.
class _FloatingBottomBar extends StatelessWidget {
  final List<NavDestinationItem> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onPostTap;

  const _FloatingBottomBar({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelect,
    required this.onPostTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    final homeItem = destinations[0];
    final searchItem = destinations.length > 1 ? destinations[1] : destinations[0];
    final activityItem = destinations.length > 2 ? destinations[2] : destinations[0];
    final profileItem = destinations.length > 3 ? destinations[3] : destinations[0];

    return SafeArea(
      key: const Key('app_shell_bottom_bar'),
      top: false,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: isDark ? AppColors.navyRaised : AppColors.navy,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : const Color(0x33F6EFE0),
              width: 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.16),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // 0: Home
              _buildTabPill(
                context: context,
                index: 0,
                item: homeItem,
                isSelected: selectedIndex == 0,
              ),

              // 1: Search
              _buildTabPill(
                context: context,
                index: 1,
                item: searchItem,
                isSelected: selectedIndex == 1,
              ),

              // Center: Black + Post button
              _buildCenterPostButton(context),

              // 2: Activity
              _buildTabPill(
                context: context,
                index: 2,
                item: activityItem,
                isSelected: selectedIndex == 2,
              ),

              // 3: Profile / Admin
              _buildTabPill(
                context: context,
                index: 3,
                item: profileItem,
                isSelected: selectedIndex == 3,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabPill({
    required BuildContext context,
    required int index,
    required NavDestinationItem item,
    required bool isSelected,
  }) {
    final isDark = context.isDarkMode;
    final t = context.text;
    final activeColor = isDark ? AppColors.cream : AppColors.creamSurface;
    final idleColor = isDark ? AppColors.darkTextTertiary : const Color(0x99FFFBF2);

    return Expanded(
      child: GestureDetector(
        key: item.tourKey,
        behavior: HitTestBehavior.opaque,
        onTap: () => onSelect(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSelected ? item.filledIcon : item.lineIcon,
              size: 20,
              color: isSelected ? activeColor : idleColor,
            ),
            const SizedBox(height: 3),
            Text(
              item.label,
              style: isSelected
                  ? t.smallStrong.copyWith(
                      fontSize: 11,
                      color: activeColor,
                    )
                  : t.small.copyWith(
                      fontSize: 11,
                      color: idleColor,
                    ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (isSelected) ...[
              const SizedBox(height: 2),
              Container(
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  color: AppColors.hotPink,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCenterPostButton(BuildContext context) {
    final isDark = context.isDarkMode;
    return GestureDetector(
      key: TourController.postKey,
      onTap: onPostTap,
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: isDark ? AppColors.creamSurface : AppColors.navyDeep,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(
          CupertinoIcons.plus,
          color: isDark ? AppColors.navy : AppColors.cream,
          size: 22,
        ),
      ),
    );
  }
}
