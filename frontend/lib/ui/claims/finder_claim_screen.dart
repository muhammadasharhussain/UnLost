// lib/ui/claims/finder_claim_screen.dart
//
// FINDER CLAIM SCREEN — ORDERED MOBILE SECTIONS:
// 1. Lost Report Summary: Title, campus area, category
// 2. Finder Description: Where the item is safely kept, description
// Sticky Send Match to Admin button at bottom.

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/section_panel.dart';
import '../../data/models/item_model.dart';
import '../../providers/claims_provider.dart';

class FinderClaimScreen extends StatefulWidget {
  final ItemModel item; // The lost report

  const FinderClaimScreen({super.key, required this.item});

  @override
  State<FinderClaimScreen> createState() => _FinderClaimScreenState();
}

class _FinderClaimScreenState extends State<FinderClaimScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descController = TextEditingController();
  bool _isSubmitting = false;
  String? _error;

  @override
  void dispose() {
    _descController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    final claimsProv = context.read<ClaimsProvider>();
    final claim = await claimsProv.submitFinderClaim(
      itemId: widget.item.id,
      foundDescription: _descController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (claim != null) {
      _showSentDialog();
    } else {
      setState(
        () => _error = claimsProv.errorMessage ?? 'Could not send. Try again.',
      );
    }
  }

  void _showSentDialog() {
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
              Text('Match Reported', style: t.h3),
            ],
          ),
          content: Text(
            'Your found-item report has been forwarded to campus admin. Once verified, the owner will receive a notification to confirm.',
            style: t.body,
          ),
          actions: [
            CustomButton(
              text: 'Done',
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

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text('Found Missing Item', style: t.h3),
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
            text: _isSubmitting ? 'Sending...' : 'Send Match to Admin',
            variant: ButtonVariant.primary,
            isLoading: _isSubmitting,
            onPressed: () {
              HapticFeedback.mediumImpact();
              _submit();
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
            // ── SECTION 1: LOST REPORT SUMMARY ──────────────────────────
            SectionPanel(
              title: widget.item.title,
              subtitle:
                  'Lost at ${widget.item.campusArea} • ${widget.item.category.toUpperCase()}',
              icon: CupertinoIcons.search,
              revealIndex: 0,
              child: Text(
                widget.item.description,
                style: t.body,
              ),
            ),

            // ── SECTION 2: FINDER DETAILS ───────────────────────────────
            SectionPanel(
              title: 'What did you find?',
              subtitle:
                  'Describe the item and where you are holding it safely on campus.',
              icon: CupertinoIcons.hand_raised_fill,
              revealIndex: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomTextField(
                    controller: _descController,
                    hintText:
                        'e.g. Found near Student Centre. I placed it with the front desk staff...',
                    maxLines: 4,
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 10),
                    Text(_error!, style: t.smallError),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
