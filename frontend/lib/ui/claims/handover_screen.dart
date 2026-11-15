// lib/ui/claims/handover_screen.dart
//
// HANDOVER SCREEN — ORDERED MOBILE SECTIONS:
// 1. Safety Notice: Campus verification rules and public meeting points
// 2. ID Checklist: Three mandatory checks
// 3. Handover OTP Code: Monospace input for 6-digit pickup code
// Sticky Confirm Handover button at bottom.

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/section_panel.dart';
import '../../features/reviews/review_sheet.dart';
import '../../providers/auth_provider.dart';
import '../../providers/claims_provider.dart';
import '../../providers/items_provider.dart';

class HandoverScreen extends StatefulWidget {
  final String claimId;

  const HandoverScreen({
    super.key,
    required this.claimId,
  });

  @override
  State<HandoverScreen> createState() => _HandoverScreenState();
}

class _HandoverScreenState extends State<HandoverScreen> {
  bool _idPhysicalChecked = false;
  bool _idPhotoMatches = false;
  bool _studentEnrollmentVerified = false;

  final _codeController = TextEditingController();
  bool _isSubmitting = false;
  String? _errorMessage;

  bool get _isChecklistComplete =>
      _idPhysicalChecked && _idPhotoMatches && _studentEnrollmentVerified;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _verifyHandover() async {
    final code = _codeController.text.trim();
    if (code.length != 6) {
      setState(
        () => _errorMessage =
            'Please enter all 6 digits of the handover code.',
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final claimsProv = context.read<ClaimsProvider>();
    final success = await claimsProv.verifyHandover(widget.claimId, code);

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (success) {
      final claim = claimsProv.claims
          .where((c) => c.id == widget.claimId)
          .firstOrNull;
      if (claim != null) {
        final currentUserId =
            context.read<AuthProvider>().currentUser?.id ?? '';
        final otherUserId = claim.claimantId == currentUserId
            ? (context
                    .read<ItemsProvider>()
                    .items
                    .where((i) => i.id == claim.itemId)
                    .firstOrNull
                    ?.userId ??
                '')
            : claim.claimantId;
        final otherUserName = claim.claimantId == currentUserId
            ? 'Finder'
            : claim.claimantName;

        if (otherUserId.isNotEmpty) {
          ReviewSheet.show(
            context,
            caseId: claim.itemId,
            viewerId: currentUserId,
            aboutUserId: otherUserId,
            aboutName: otherUserName,
          );
        }
      }
      Navigator.pop(context, true);
    } else {
      setState(
        () => _errorMessage =
            claimsProv.errorMessage ?? 'Invalid handover code. Please check.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.text;
    final isDark = context.isDarkMode;
    final p = context.palette;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text('Campus Handover', style: t.h3),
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
            text: _isSubmitting ? 'Verifying Code...' : 'Complete Handover',
            variant: ButtonVariant.primary,
            isLoading: _isSubmitting,
            onPressed: _isChecklistComplete
                ? () {
                    HapticFeedback.mediumImpact();
                    _verifyHandover();
                  }
                : null,
          ),
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(top: 8, bottom: 24),
        children: [
          // ── SECTION 1: SAFETY REMINDER ───────────────────────────────
          SectionPanel(
            title: 'Campus Safe Exchange Protocol',
            subtitle:
                'Meet only at designated campus locations during daytime hours.',
            icon: CupertinoIcons.shield_lefthalf_fill,
            revealIndex: 0,
            child: Text(
              'Recommended meeting spots: Campus Security Desk, Student Union Information Desk, or Library Main Lobby.',
              style: t.smallMuted,
            ),
          ),

          // ── SECTION 2: ID CHECKLIST ──────────────────────────────────
          SectionPanel(
            title: 'Student ID Verification',
            subtitle: 'Confirm all three items before asking for the code',
            icon: CupertinoIcons.checkmark_shield_fill,
            revealIndex: 1,
            child: Column(
              children: [
                CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  activeColor: AppColors.mint,
                  checkColor: AppColors.indigoDeep,
                  title: Text('Physical University ID Card presented',
                      style: t.body),
                  value: _idPhysicalChecked,
                  onChanged: (val) {
                    HapticFeedback.selectionClick();
                    setState(() => _idPhysicalChecked = val ?? false);
                  },
                ),
                CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  activeColor: AppColors.mint,
                  checkColor: AppColors.indigoDeep,
                  title: Text('Photo on card matches person in front of you',
                      style: t.body),
                  value: _idPhotoMatches,
                  onChanged: (val) {
                    HapticFeedback.selectionClick();
                    setState(() => _idPhotoMatches = val ?? false);
                  },
                ),
                CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  activeColor: AppColors.mint,
                  checkColor: AppColors.indigoDeep,
                  title: Text('Student ID number verified active',
                      style: t.body),
                  value: _studentEnrollmentVerified,
                  onChanged: (val) {
                    HapticFeedback.selectionClick();
                    setState(() => _studentEnrollmentVerified = val ?? false);
                  },
                ),
              ],
            ),
          ),

          // ── SECTION 3: HANDOVER OTP CODE ─────────────────────────────
          SectionPanel(
            title: 'Enter 6-Digit Pickup Code',
            subtitle: 'Ask the claimant to read out their pickup code',
            icon: CupertinoIcons.qrcode,
            revealIndex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _codeController,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  textAlign: TextAlign.center,
                  style: t.display.copyWith(
                    letterSpacing: 8,
                    fontSize: 28,
                    color: isDark ? AppColors.mint : AppColors.indigoDeep,
                  ),
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: '000000',
                    hintStyle: t.display.copyWith(
                      letterSpacing: 8,
                      fontSize: 28,
                      color: p.textDim.withValues(alpha: 0.3),
                    ),
                    filled: true,
                    fillColor:
                        isDark ? AppColors.indigoDeep : AppColors.lavenderSoft,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: p.hairline),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: p.hairline),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                          color: AppColors.mint, width: 1.5),
                    ),
                  ),
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 8),
                  Text(_errorMessage!, style: t.smallError),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
