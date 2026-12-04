// lib/core/utils/status_labels.dart
import '../../data/models/item_model.dart';

/// Single canonical mapping from internal status enums to friendly human labels.
/// Used across every screen so raw enum strings (e.g. `passed_to_finder`,
/// `awaiting_admin`, `handover_pending`) never appear in the UI.
String friendlyStatusLabel(String rawStatus) {
  switch (rawStatus.trim().toLowerCase()) {
    case 'pending_review':
      return 'Under admin review';
    case 'awaiting_admin':
      return 'Admin is checking';
    case 'passed_to_finder':
      return 'Waiting for your review';
    case 'approved':
      return 'Approved';
    case 'active':
      return 'Active';
    case 'claim_pending':
      return 'Claim in review';
    case 'handover_pending':
      return 'Ready for pickup';
    case 'resolved':
      return 'Returned';
    case 'rejected':
      return 'Rejected';
    case 'rejected_fake':
      return 'Flagged as invalid';
    case 'closed_other_approved':
      return 'Closed: another claim was approved';
    default:
      final cleaned = rawStatus.replaceAll('_', ' ').trim();
      if (cleaned.isEmpty) return 'In progress';
      return cleaned[0].toUpperCase() + cleaned.substring(1).toLowerCase();
  }
}

/// Returns a real numeric case number label (e.g. "Case #104") derived from
/// [ItemModel.caseNumber]. Returns null if no numeric counter exists, so the
/// UI hides the label rather than showing placeholder text like "Case #ITEM".
String? caseNumberLabel(ItemModel item) {
  final n = item.caseNumber;
  if (n == null || n <= 0) return null;
  return 'Case #$n';
}

/// Friendly title for a claim card. Never shows raw ID prefixes like "Claim #clai".
String claimCardTitle(String claimantName) {
  final clean = claimantName.trim();
  if (clean.isEmpty) return 'Claim';
  return 'Claim by $clean';
}
