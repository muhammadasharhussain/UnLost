// lib/ui/search/search_screen.dart
import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/categories.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/beam_search_bar.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/list_row.dart';
import '../../core/widgets/section_panel.dart';
import '../../providers/items_provider.dart';
import '../items/item_detail_screen.dart';
import '../items/post_lost_screen.dart';

class SearchScreen extends StatefulWidget {
  final bool autoFocus;

  const SearchScreen({
    super.key,
    this.autoFocus = true,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  Timer? _debounceTimer;

  String _query = '';
  String _typeFilter = 'all'; // all, lost, found
  String _categoryFilter = 'all'; // all or category id

  List<String> _recentSearches = [];
  static const String _prefRecentSearchesKey = 'unlost_recent_searches_v1';

  @override
  void initState() {
    super.initState();
    _loadRecentSearches();
    _searchController.addListener(_onSearchInputChanged);
  }

  Future<void> _loadRecentSearches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_prefRecentSearchesKey) ?? [];
      if (mounted) {
        setState(() => _recentSearches = list);
      }
    } catch (_) {}
  }

  Future<void> _saveRecentSearch(String term) async {
    final trimmed = term.trim();
    if (trimmed.isEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final updated = List<String>.from(_recentSearches);
      updated.remove(trimmed);
      updated.insert(0, trimmed);
      if (updated.length > 5) {
        updated.removeRange(5, updated.length);
      }
      await prefs.setStringList(_prefRecentSearchesKey, updated);
      if (mounted) {
        setState(() => _recentSearches = updated);
      }
    } catch (_) {}
  }

  Future<void> _clearRecentSearches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefRecentSearchesKey);
      if (mounted) {
        setState(() => _recentSearches = []);
      }
    } catch (_) {}
  }

  void _onSearchInputChanged() {
    final text = _searchController.text;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted && _query != text) {
        setState(() {
          _query = text;
        });
        if (text.trim().isNotEmpty) {
          _saveRecentSearch(text);
        }
      }
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final itemsProv = context.watch<ItemsProvider>();
    final allItems = itemsProv.items;
    final isDark = context.isDarkMode;
    final t = context.text;
    final p = context.palette;

    // Filter items
    final results = allItems.where((item) {
      if (_typeFilter == 'lost' && !item.isLost) return false;
      if (_typeFilter == 'found' && !item.isFound) return false;
      if (_categoryFilter != 'all' && item.category != _categoryFilter) return false;

      if (_query.trim().isNotEmpty) {
        final q = _query.toLowerCase().trim();
        final matchTitle = item.title.toLowerCase().contains(q);
        final matchDesc = item.description.toLowerCase().contains(q);
        final matchArea = item.area.toLowerCase().contains(q);
        final matchCat = item.category.toLowerCase().contains(q);
        if (!matchTitle && !matchDesc && !matchArea && !matchCat) {
          return false;
        }
      }
      return true;
    }).toList();

    final isSearching = _query.trim().isNotEmpty || _typeFilter != 'all' || _categoryFilter != 'all';

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(top: 12, bottom: 96),
          children: [
            // ── TOP SEARCH BAR ───────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: BeamSearchBar(
                controller: _searchController,
                focusNode: _focusNode,
                autofocus: widget.autoFocus,
                hint: 'Search by keyword, item, area...',
                onClear: () {
                  _searchController.clear();
                  setState(() => _query = '');
                },
              ),
            ),
            const SizedBox(height: 12),

            // ── FILTER CHIPS ROW ──────────────────────────────────────
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _buildTypeChip('All Types', 'all'),
                  const SizedBox(width: 6),
                  _buildTypeChip('Lost', 'lost'),
                  const SizedBox(width: 6),
                  _buildTypeChip('Found', 'found'),
                  const SizedBox(width: 10),
                  Container(width: 1, height: 20, color: p.hairline),
                  const SizedBox(width: 10),
                  _buildCategoryChip('All Categories', 'all'),
                  for (final cat in ItemCategories.all) ...[
                    const SizedBox(width: 6),
                    _buildCategoryChip(cat.name, cat.id),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),

            // ── RECENT SEARCHES (BEFORE TYPING OR ALWAYS PINNED) ─────
            if (!isSearching && _recentSearches.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SectionPanel(
                  title: 'Recent Searches',
                  actionLabel: 'Clear',
                  onActionTap: _clearRecentSearches,
                  revealIndex: 0,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final term in _recentSearches)
                        ActionChip(
                          label: Text(
                            term,
                            style: t.smallStrong.copyWith(
                              color: isDark ? AppColors.cream : AppColors.navy,
                            ),
                          ),
                          backgroundColor: isDark ? AppColors.navyRaised : AppColors.creamRow,
                          side: BorderSide(color: p.hairline),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            _searchController.text = term;
                            setState(() => _query = term);
                          },
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],

            // ── POPULAR CAMPUS SUGGESTIONS (WHEN IDLE) ─────────────────
            if (!isSearching) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SectionPanel(
                  title: 'Popular on Campus',
                  subtitle: 'Common items reported this week',
                  revealIndex: 1,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildSuggestionChip('Student ID card'),
                      _buildSuggestionChip('MacBook charger'),
                      _buildSuggestionChip('AirPods'),
                      _buildSuggestionChip('Car keys'),
                      _buildSuggestionChip('Water bottle'),
                      _buildSuggestionChip('Black wallet'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],

            // ── RESULTS OR EMPTY STATE ────────────────────────────────
            if (isSearching && results.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                child: SectionPanel(
                  title: 'Nothing found yet',
                  subtitle: 'No campus items match your current search criteria.',
                  revealIndex: 0,
                  child: Column(
                    children: [
                      const SizedBox(height: 12),
                      CustomButton(
                        text: 'Report it as lost',
                        icon: CupertinoIcons.plus,
                        variant: ButtonVariant.primary,
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const PostLostScreen()),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              )
            else if (results.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SectionPanel(
                  title: isSearching ? 'Search Results (${results.length})' : 'All Campus Items',
                  subtitle: 'Real-time verified campus posts',
                  revealIndex: 0,
                  child: Column(
                    children: [
                      for (int i = 0; i < results.length; i++) ...[
                        ListRow(
                          title: results[i].title,
                          subtitle:
                              '${results[i].area} • ${DateFormat('MMM d').format(results[i].dateTime)}',
                          icon: results[i].isFound
                              ? CupertinoIcons.checkmark_circle_fill
                              : CupertinoIcons.search,
                          iconBg: results[i].isFound
                              ? (isDark ? AppColors.navyRaised : AppColors.creamRow)
                              : (isDark ? AppColors.navyRaised : AppColors.navy),
                          iconColor: results[i].isFound
                              ? AppColors.hotPink
                              : AppColors.cream,
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: results[i].isFound
                                  ? (isDark ? AppColors.navyRaised : AppColors.creamRow)
                                  : AppColors.navy,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              results[i].isFound ? 'FOUND' : 'LOST',
                              style: TextStyle(
                                fontFamily: AppText.monoFamily,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: results[i].isFound
                                    ? (isDark ? AppColors.cream : AppColors.navy)
                                    : AppColors.cream,
                              ),
                            ),
                          ),
                          onTap: () {
                            HapticFeedback.lightImpact();
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ItemDetailScreen(itemId: results[i].id),
                              ),
                            );
                          },
                        ),
                        if (i < results.length - 1) const SizedBox(height: 8),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeChip(String label, String value) {
    final isSelected = _typeFilter == value;
    final isDark = context.isDarkMode;
    final p = context.palette;
    final t = context.text;

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _typeFilter = value);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? AppColors.creamSurface : AppColors.navy)
              : (isDark ? AppColors.navyRaised : AppColors.creamSurface),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? (isDark ? AppColors.creamSurface : AppColors.navy)
                : p.hairline,
          ),
        ),
        child: Text(
          label,
          style: t.smallStrong.copyWith(
            fontSize: 12,
            color: isSelected
                ? (isDark ? AppColors.navy : AppColors.creamSurface)
                : p.text,
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String label, String value) {
    final isSelected = _categoryFilter == value;
    final isDark = context.isDarkMode;
    final p = context.palette;
    final t = context.text;

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _categoryFilter = value);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? AppColors.creamSurface : AppColors.navy)
              : (isDark ? AppColors.navyRaised : AppColors.creamSurface),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? (isDark ? AppColors.creamSurface : AppColors.navy)
                : p.hairline,
          ),
        ),
        child: Text(
          label,
          style: t.smallStrong.copyWith(
            fontSize: 12,
            color: isSelected
                ? (isDark ? AppColors.navy : AppColors.creamSurface)
                : p.text,
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestionChip(String text) {
    final isDark = context.isDarkMode;
    final t = context.text;
    final p = context.palette;

    return ActionChip(
      avatar: const Icon(CupertinoIcons.search, size: 14, color: AppColors.hotPink),
      label: Text(
        text,
        style: t.smallStrong.copyWith(
          color: isDark ? AppColors.cream : AppColors.navy,
        ),
      ),
      backgroundColor: isDark ? AppColors.navyRaised : AppColors.creamRow,
      side: BorderSide(color: p.hairline),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onPressed: () {
        HapticFeedback.selectionClick();
        _searchController.text = text;
        setState(() => _query = text);
        _saveRecentSearch(text);
      },
    );
  }
}
