// lib/ui/items/post_found_screen.dart
//
// POST FOUND SCREEN — ORDERED MOBILE SECTIONS:
// Full-screen step-by-step flow (Step 1 of 3 with top progress bar):
// - Step 1: Category & Found Item Title (What)
// - Step 2: Campus Location & Date Found (Where & When)
// - Step 3: Secret Ownership Verification Answers (Verification & Post)
// Sticky Next / Submit button at bottom.

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/categories.dart';
import '../../core/matching/case_recommender.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/case_card.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/section_panel.dart';
import '../../data/models/item_model.dart';
import '../../providers/items_provider.dart';
import 'item_detail_screen.dart';

class PostFoundScreen extends StatefulWidget {
  final String? initialCategory;
  final String? initialTitle;
  final String? initialArea;

  const PostFoundScreen({
    super.key,
    this.initialCategory,
    this.initialTitle,
    this.initialArea,
  });

  @override
  State<PostFoundScreen> createState() => _PostFoundScreenState();
}

class _PostFoundScreenState extends State<PostFoundScreen> {
  final _formKey = GlobalKey<FormState>();

  int _step = 1; // 1: What, 2: Where & When, 3: Verification & Post

  late String _selectedCategory;
  late String _selectedArea;
  late DateTime _selectedDate;
  String _dateOption = 'today';
  bool _isOtherArea = false;
  final _otherAreaController = TextEditingController();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _answer1Controller = TextEditingController();
  final _answer2Controller = TextEditingController();

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory ?? ItemCategories.all.first.id;
    _selectedArea = widget.initialArea ?? AppConstants.campusAreas.first;
    _selectedDate = DateTime.now();
    if (widget.initialTitle != null) {
      _titleController.text = widget.initialTitle!;
    }
  }

  @override
  void dispose() {
    _otherAreaController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    _answer1Controller.dispose();
    _answer2Controller.dispose();
    super.dispose();
  }

  Future<void> _submitFoundReport() async {
    setState(() => _isSubmitting = true);
    final area = _isOtherArea
        ? _otherAreaController.text.trim()
        : _selectedArea;

    final item = await context.read<ItemsProvider>().reportFound(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          category: _selectedCategory,
          area: area,
          dateTime: _selectedDate,
          hiddenFields: [
            _answer1Controller.text.trim(),
            _answer2Controller.text.trim(),
          ],
        );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (item != null) {
      final itemsProv = context.read<ItemsProvider>();
      final lostItems =
          itemsProv.items.where((i) => !i.isFound && i.isApproved).toList();
      final matches = CaseRecommender.findPotentialMatches(item, lostItems)
          .map((r) => r.item)
          .toList();

      if (matches.isNotEmpty) {
        _showMatchBottomSheet(item, matches);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Found report submitted for admin verification!'),
            duration: Duration(seconds: 3),
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  void _showMatchBottomSheet(ItemModel foundItem, List<ItemModel> matches) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final t = ctx.text;
        final isDark = ctx.isDarkMode;
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? AppColors.indigoRaised : AppColors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Matching Lost Reports Found!', style: t.h2),
              const SizedBox(height: 6),
              Text(
                'Students reported missing items that match what you found.',
                style: t.smallMuted,
              ),
              const SizedBox(height: 16),
              for (final match in matches.take(2))
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: CaseCard(
                    item: match,
                    viewerId: foundItem.posterId,
                    viewerIsAdmin: false,
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ItemDetailScreen(itemId: match.id),
                        ),
                      );
                    },
                  ),
                ),
              CustomButton(
                text: 'Done',
                variant: ButtonVariant.primary,
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.text;
    final isDark = context.isDarkMode;
    final p = context.palette;

    final config = ItemCategories.getById(_selectedCategory);
    final q1 = config.questions.isNotEmpty ? config.questions[0] : 'Identifying features';
    final q2 = config.questions.length > 1 ? config.questions[1] : 'Serial number / brand';

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text('Report Found Item', style: t.h3),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(CupertinoIcons.arrow_left),
          onPressed: () {
            if (_step > 1) {
              setState(() => _step--);
            } else {
              Navigator.pop(context);
            }
          },
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          decoration: BoxDecoration(
            color: isDark ? AppColors.navyDeep : AppColors.creamSurface,
            border: Border(top: BorderSide(color: p.hairline)),
          ),
          child: CustomButton(
            text: _step == 3
                ? (_isSubmitting ? 'Submitting...' : 'Submit Found Report')
                : 'Continue',
            variant: ButtonVariant.primary,
            isLoading: _isSubmitting,
            onPressed: () {
              HapticFeedback.lightImpact();
              if (_step == 1) {
                if (_titleController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter an item name')),
                  );
                  return;
                }
                setState(() => _step = 2);
              } else if (_step == 2) {
                setState(() => _step = 3);
              } else {
                _submitFoundReport();
              }
            },
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(top: 8, bottom: 24),
          children: [
            // Step progress bar (Step 1 of 3)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('STEP $_step OF 3', style: t.eyebrowPink),
                      Text(
                        _step == 1
                            ? 'What was found?'
                            : (_step == 2 ? 'Where & when?' : 'Secret Proof'),
                        style: t.captionDim,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: _step / 3.0,
                      minHeight: 6,
                      backgroundColor: isDark
                          ? AppColors.navyRaised
                          : AppColors.creamRow,
                      valueColor: const AlwaysStoppedAnimation(AppColors.hotPink),
                    ),
                  ),
                ],
              ),
            ),

            // ── STEP 1: WHAT WAS FOUND? ───────────────────────────────────
            if (_step == 1) ...[
              SectionPanel(
                title: 'Item Category',
                subtitle: 'Select the matching campus category',
                revealIndex: 0,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final cat in ItemCategories.all)
                      InkWell(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedCategory = cat.id);
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: _selectedCategory == cat.id
                                ? (isDark ? AppColors.creamSurface : AppColors.navy)
                                : (isDark
                                    ? AppColors.navyRaised
                                    : AppColors.creamRow),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _selectedCategory == cat.id
                                  ? (isDark ? AppColors.creamSurface : AppColors.navy)
                                  : p.hairline,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                cat.icon,
                                size: 14,
                                color: _selectedCategory == cat.id
                                    ? (isDark ? AppColors.navy : AppColors.creamSurface)
                                    : p.text,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                cat.name,
                                style: _selectedCategory == cat.id
                                    ? t.captionDim.copyWith(
                                        color: isDark ? AppColors.navy : AppColors.creamSurface,
                                        fontWeight: FontWeight.w700,
                                      )
                                    : t.captionDim,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SectionPanel(
                title: 'Found Item Title',
                subtitle: 'Give a brief title (e.g. HydroFlask, Car Keys)',
                revealIndex: 1,
                child: CustomTextField(
                  controller: _titleController,
                  hintText: 'Enter found item title...',
                ),
              ),
            ],

            // ── STEP 2: WHERE & WHEN? ─────────────────────────────────────
            if (_step == 2) ...[
              SectionPanel(
                title: 'Campus Area Found',
                subtitle: 'Where on campus did you pick up this item?',
                revealIndex: 0,
                child: Column(
                  children: [
                    for (final area in AppConstants.campusAreas)
                      RadioListTile<String>(
                        title: Text(area, style: t.body),
                        value: area,
                        groupValue: _selectedArea,
                        activeColor: AppColors.mint,
                        onChanged: (val) {
                          HapticFeedback.selectionClick();
                          setState(() {
                            _selectedArea = val!;
                            _isOtherArea = false;
                          });
                        },
                      ),
                  ],
                ),
              ),
              SectionPanel(
                title: 'When was it found?',
                revealIndex: 1,
                child: Row(
                  children: [
                    Expanded(
                      child: CupertinoSegmentedControl<String>(
                        children: const {
                          'today': Padding(
                              padding: EdgeInsets.all(8), child: Text('Today')),
                          'yesterday': Padding(
                              padding: EdgeInsets.all(8),
                              child: Text('Yesterday')),
                        },
                        groupValue: _dateOption,
                        selectedColor: isDark ? AppColors.creamSurface : AppColors.navy,
                        borderColor: p.hairline,
                        onValueChanged: (val) {
                          HapticFeedback.selectionClick();
                          setState(() {
                            _dateOption = val;
                            if (val == 'today') {
                              _selectedDate = DateTime.now();
                            } else {
                              _selectedDate = DateTime.now()
                                  .subtract(const Duration(days: 1));
                            }
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // ── STEP 3: SECRET VERIFICATION ANSWERS ───────────────────────
            if (_step == 3) ...[
              SectionPanel(
                title: 'Secret Verification Proof',
                subtitle:
                    'Keep these private. Claimants will answer these questions to prove ownership.',
                icon: CupertinoIcons.lock_shield_fill,
                revealIndex: 0,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Question 1: $q1', style: t.bodyStrong),
                    const SizedBox(height: 6),
                    CustomTextField(
                      controller: _answer1Controller,
                      hintText: 'Enter secret answer 1...',
                    ),
                    const SizedBox(height: 14),
                    Text('Question 2: $q2', style: t.bodyStrong),
                    const SizedBox(height: 6),
                    CustomTextField(
                      controller: _answer2Controller,
                      hintText: 'Enter secret answer 2...',
                    ),
                  ],
                ),
              ),
              SectionPanel(
                title: 'Public Description',
                subtitle:
                    'Do NOT reveal the secret answers above in the public description.',
                revealIndex: 1,
                child: CustomTextField(
                  controller: _descriptionController,
                  hintText: 'Enter general appearance and where to meet...',
                  maxLines: 3,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
