// lib/ui/claims/claim_form_screen.dart
//
// CLAIM FORM SCREEN — ORDERED MOBILE SECTIONS:
// 1. Found Item Summary: Item title, location, category
// 2. Ownership Proof: Form fields for secret verification questions
// Sticky Submit Claim button at bottom.

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/constants/categories.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/section_panel.dart';
import '../../data/models/item_model.dart';
import '../../providers/claims_provider.dart';

class ClaimFormScreen extends StatefulWidget {
  final ItemModel item;

  const ClaimFormScreen({
    super.key,
    required this.item,
  });

  @override
  State<ClaimFormScreen> createState() => _ClaimFormScreenState();
}

class _ClaimFormScreenState extends State<ClaimFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _answer1Controller = TextEditingController();
  final _answer2Controller = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _answer1Controller.dispose();
    _answer2Controller.dispose();
    super.dispose();
  }

  Future<void> _submitClaim() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final claimsProv = context.read<ClaimsProvider>();
    final claim = await claimsProv.submitClaim(
      itemId: widget.item.id,
      answers: [
        _answer1Controller.text.trim(),
        _answer2Controller.text.trim(),
      ],
    );

    setState(() => _isSubmitting = false);

    if (claim != null && mounted) {
      _showSuccessDialog();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            claimsProv.errorMessage ?? 'Could not submit claim. Try again.',
          ),
        ),
      );
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        final t = ctx.text;
        final p = ctx.palette;
        return AlertDialog(
          backgroundColor: p.panel,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              const Icon(CupertinoIcons.checkmark_circle_fill,
                  color: AppColors.hotPink, size: 24),
              const SizedBox(width: 8),
              Text('Claim Submitted', style: t.h3),
            ],
          ),
          content: Text(
            'Your proof has been submitted to the finder for verification. You can track progress under Activity.',
            style: t.body,
          ),
          actions: [
            CustomButton(
              text: 'View Activity',
              variant: ButtonVariant.primary,
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context);
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.text;
    final isDark = context.isDarkMode;
    final p = context.palette;

    final q1 = AppCategories.getVerificationQuestion1(widget.item.category);
    final q2 = AppCategories.getVerificationQuestion2(widget.item.category);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text('Claim Found Item', style: t.h3),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(CupertinoIcons.arrow_left),
          onPressed: () => Navigator.pop(context),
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
            text: _isSubmitting ? 'Submitting Claim...' : 'Submit Claim & Proof',
            variant: ButtonVariant.primary,
            isLoading: _isSubmitting,
            onPressed: () {
              HapticFeedback.mediumImpact();
              _submitClaim();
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
            // ── SECTION 1: FOUND ITEM SUMMARY ───────────────────────────
            SectionPanel(
              title: widget.item.title,
              subtitle:
                  'Found at ${widget.item.campusArea} • ${widget.item.category.toUpperCase()}',
              icon: CupertinoIcons.hand_raised_fill,
              revealIndex: 0,
              child: Text(
                widget.item.description,
                style: t.body,
              ),
            ),

            // ── SECTION 2: PROOF OF OWNERSHIP ───────────────────────────
            SectionPanel(
              title: 'Secret Ownership Proof',
              subtitle:
                  'Answer the verification questions set by the finder. Be as specific as possible.',
              icon: CupertinoIcons.lock_shield_fill,
              revealIndex: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Question 1: $q1', style: t.bodyStrong),
                  const SizedBox(height: 6),
                  CustomTextField(
                    controller: _answer1Controller,
                    hintText: 'Enter your answer...',
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),
                  Text('Question 2: $q2', style: t.bodyStrong),
                  const SizedBox(height: 6),
                  CustomTextField(
                    controller: _answer2Controller,
                    hintText: 'Enter your answer...',
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
