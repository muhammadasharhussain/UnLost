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
import '../../ui/items/post_found_screen.dart';
import '../../ui/items/post_lost_screen.dart';

class NavDestinationItem {
  final String id;
  final IconData lineIcon;
  final IconData filledIcon;
  final String label;
  final GlobalKey? tourKey;

  const NavDestinationItem({
    required this.id,
    required this.lineIcon,
    required this.filledIcon,
    required this.label,
    this.tourKey,
  });
}

/// Mobile Fintech App Frame (Phone layout only, 360-430px).
/// Floating rounded bottom navigation bar driven by an ordered destination list.
/// The '+' Post button is an action only (opens Post flow, has no page index, does not alter tab selection).
class AppShell extends StatelessWidget {
  final String selectedTabId;
  final ValueChanged<String> onSelectTab;
  final List<NavDestinationItem> destinations;
  final Widget child;
  final String? title;
  final List<Widget>? actions;
  final bool showBottomNav;

  const AppShell({
    super.key,
    required this.selectedTabId,
    required this.onSelectTab,
    required this.destinations,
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
    final isDark = context.isDarkMode;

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
                selectedTabId: selectedTabId,
                onSelectTab: (id) {
                  HapticFeedback.selectionClick();
                  onSelectTab(id);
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
  final String selectedTabId;
  final ValueChanged<String> onSelectTab;
  final VoidCallback onPostTap;

  const _FloatingBottomBar({
    required this.destinations,
    required this.selectedTabId,
    required this.onSelectTab,
    required this.onPostTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    // Ordered destinations:
    // Insert center '+' Post button at middle
    final leftTabs = <NavDestinationItem>[];
    final rightTabs = <NavDestinationItem>[];

    final half = (destinations.length / 2).ceil();
    for (int i = 0; i < destinations.length; i++) {
      if (i < half) {
        leftTabs.add(destinations[i]);
      } else {
        rightTabs.add(destinations[i]);
      }
    }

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
              for (final item in leftTabs)
                _buildTabPill(
                  context: context,
                  item: item,
                  isSelected: selectedTabId == item.id,
                ),

              // Center: Action-only '+' Post button (has no page index)
              _buildCenterPostButton(context),

              for (final item in rightTabs)
                _buildTabPill(
                  context: context,
                  item: item,
                  isSelected: selectedTabId == item.id,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabPill({
    required BuildContext context,
    required NavDestinationItem item,
    required bool isSelected,
  }) {
    final isDark = context.isDarkMode;
    final t = context.text;
    final activeColor = isDark ? AppColors.cream : AppColors.creamSurface;
    final idleColor = isDark ? AppColors.darkTextTertiary : const Color(0x99FFFBF2);

    return Expanded(
      child: GestureDetector(
        key: Key('nav_tab_${item.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: () => onSelectTab(item.id),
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
