// lib/data/repositories/mock_app_repository.dart
import 'dart:math';
import '../models/user_model.dart';
import '../models/item_model.dart';
import '../models/claim_model.dart';
import '../models/chat_message_model.dart';
import '../models/review_model.dart';
import '../../core/constants/categories.dart';
import '../../core/matching/match_scorer.dart';
import 'app_repository.dart';
import 'seed_data.dart';

class MockAppRepository implements AppRepository {
  final Random _random = Random();

  late List<UserModel> _users;
  late List<ItemModel> _items;
  late List<ClaimModel> _claims;
  late List<ChatMessageModel> _chatMessages;
  late List<ReviewModel> _reviews;
  UserModel? _currentUser;

  bool _simulateErrors = false;
  final bool delayEnabled;
  int _nextCaseNumber = 101;
  final Map<String, int> _otpFailedAttempts = {};
  static const int _maxOtpAttempts = 5;

  @override
  bool get simulateErrors => _simulateErrors;

  @override
  set simulateErrors(bool value) {
    _simulateErrors = value;
  }

  MockAppRepository({this.delayEnabled = true}) {
    _users = List.from(SeedData.initialUsers);
    _items = List.from(SeedData.initialItems);
    _claims = List.from(SeedData.initialClaims);
    _chatMessages = List.from(SeedData.initialChatMessages);
    _reviews = [
      ReviewModel(
        id: 'rev_1',
        caseId: 'item_f1_wallet',
        itemCategory: 'wallet',
        authorId: 'user_terry',
        authorName: 'Terry M.',
        aboutUserId: 'user_sarah',
        aboutName: 'Sarah Jenkins',
        rating: 5,
        outcome: 'Got my item back',
        tags: const ['Honest', 'On time', 'Easy to reach'],
        comment: 'Returned my bifold wallet with everything intact. Super grateful!',
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
      ReviewModel(
        id: 'rev_2',
        caseId: 'item_f2_iphone',
        itemCategory: 'phone',
        authorId: 'user_alex',
        authorName: 'Alex C.',
        aboutUserId: 'user_terry',
        aboutName: 'Terry Melton',
        rating: 5,
        outcome: 'Got my item back',
        tags: const ['Honest', 'Polite'],
        comment: 'Terry took great care of my iPhone 15 and met at the campus center promptly.',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];
    // Default logged in user is Terry Melton (regular student with high trust)
    _currentUser = SeedData.userTerry;
  }

  Future<void> _simulateDelay() async {
    if (!delayEnabled) return;
    final ms = 400 + _random.nextInt(450); // 400ms - 850ms
    await Future.delayed(Duration(milliseconds: ms));
    if (_simulateErrors) {
      throw Exception(
        'Simulated network failure. Flaky error mode is enabled in Demo Settings. Tap retry to test recovery.',
      );
    }
  }

  @override
  Future<UserModel> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    await _simulateDelay();

    // Strict rule: Sign up is student ONLY. No admin accounts can be registered.
    final newUser = UserModel(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      email: email,
      phone: phone,
      role: 'student', // Never admin
      trustScore: 50, // Starting baseline
      itemsReturned: 0,
      itemsRecovered: 0,
      token: 'token_${DateTime.now().millisecondsSinceEpoch}',
    );

    _users.add(newUser);
    _currentUser = newUser;
    return newUser;
  }

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    await _simulateDelay();

    // Check seeded users
    final found = _users.firstWhere(
      (u) => u.email.toLowerCase() == email.trim().toLowerCase(),
      orElse: () {
        // Fallback for custom demo login
        final u = UserModel(
          id: 'user_${DateTime.now().millisecondsSinceEpoch}',
          name: email.split('@').first,
          email: email.trim(),
          phone: '+1 (555) 012-7890',
          role: 'student',
          trustScore: 55,
          token: 'token_custom',
        );
        _users.add(u);
        return u;
      },
    );

    _currentUser = found;
    return found;
  }

  @override
  Future<UserModel?> me() async {
    if (delayEnabled) {
      await Future.delayed(const Duration(milliseconds: 250));
    }
    return _currentUser;
  }

  @override
  Future<void> logout() async {
    if (delayEnabled) {
      await Future.delayed(const Duration(milliseconds: 200));
    }
    _currentUser = null;
  }

  @override
  Future<List<ItemModel>> getItems({
    String? type,
    String? category,
    String? search,
  }) async {
    await _simulateDelay();

    return _items.where((item) {
      // ONLY approved/active items are visible on public browse!
      // Pending review, rejected, or hidden items are NOT public.
      final isPublic = item.isActive || item.isHandoverPending;
      if (!isPublic) return false;

      if (type != null && type.isNotEmpty && item.type != type) {
        return false;
      }
      if (category != null &&
          category.isNotEmpty &&
          category.toLowerCase() != 'all' &&
          item.category.toLowerCase() != category.toLowerCase()) {
        return false;
      }
      if (search != null && search.trim().isNotEmpty) {
        final query = search.trim().toLowerCase();
        final matchTitle = item.title.toLowerCase().contains(query);
        final matchDesc = item.description.toLowerCase().contains(query);
        final matchArea = item.area.toLowerCase().contains(query);
        if (!matchTitle && !matchDesc && !matchArea) return false;
      }
      return true;
    }).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<ItemModel> getItemById(String id) async {
    await _simulateDelay();
    return _items.firstWhere(
      (i) => i.id == id,
      orElse: () => throw Exception('Item not found with id $id'),
    );
  }

  @override
  Future<List<String>> getQuestions(String itemId) async {
    await _simulateDelay();
    final item = await getItemById(itemId);
    return ItemCategories.getQuestionsForCategory(item.category);
  }

  @override
  Future<List<ItemModel>> getMyItems() async {
    await _simulateDelay();
    if (_currentUser == null) return [];
    return _items
        .where((i) => i.posterId == _currentUser!.id)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<ItemModel> createItem({
    required String type,
    required String title,
    required String category,
    required String description,
    required String area,
    required DateTime dateTime,
    List<String>? hiddenFields,
  }) async {
    await _simulateDelay();
    final user = _currentUser ?? SeedData.userTerry;

    if (user.role == 'admin') {
      throw Exception('Campus administrators are reviewers only and cannot create posts.');
    }

    // Core rule: both found and lost posts ALWAYS start in pending_review
    final newItem = ItemModel(
      id: 'item_${DateTime.now().millisecondsSinceEpoch}',
      caseNumber: _nextCaseNumber++,
      type: type,
      title: title,
      category: category,
      description: description,
      area: area,
      dateTime: dateTime,
      hiddenFields: hiddenFields ?? const [],
      status: 'pending_review', // Admin must approve before public feed
      posterId: user.id,
      posterName: user.name,
      posterTrustScore: user.trustScore,
      createdAt: DateTime.now(),
    );

    _items.insert(0, newItem);
    return newItem;
  }

  @override
  Future<ClaimModel> submitClaim({
    required String itemId,
    required List<String> answers,
  }) async {
    await _simulateDelay();
    final user = _currentUser ?? SeedData.userTerry;

    if (user.role == 'admin') {
      throw Exception('Campus administrators are reviewers only and cannot submit claims.');
    }

    final item = _items.firstWhere((i) => i.id == itemId);

    // Compute real match score from finder hidden fields vs claimant answers
    final matchResult = MatchScorer.score(
      finderAnswers: item.hiddenFields,
      claimantAnswers: answers,
      category: item.category,
    );
    final int score = matchResult.score;
    final bool isHighVal = ItemCategories.isHighValueCategory(item.category);

    // Core rule: Always starts as awaiting_admin before finder sees it
    final newClaim = ClaimModel(
      id: 'claim_${DateTime.now().millisecondsSinceEpoch}',
      itemId: itemId,
      itemTitle: item.title,
      itemCategory: item.category,
      claimantId: user.id,
      claimantName: user.name,
      claimantTrustScore: user.trustScore,
      answers: answers,
      finderAnswers: item.hiddenFields,
      matchScore: score, // Kept internal / never shown to claimant
      status: 'awaiting_admin', // Goes to admin queue first!
      isHighValue: isHighVal,
      createdAt: DateTime.now(),
    );

    _claims.insert(0, newClaim);
    return newClaim;
  }

  @override
  Future<List<ClaimModel>> getMyClaims() async {
    await _simulateDelay();
    if (_currentUser == null) return [];
    return _claims
        .where((c) => c.claimantId == _currentUser!.id)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<List<ClaimModel>> getClaimsForItem(String itemId) async {
    await _simulateDelay();
    // Finder only sees claims that have passed admin review
    // Finder NEVER receives or sees the handover OTP code
    return _claims.where((c) {
      return c.itemId == itemId &&
          (c.status == 'passed_to_finder' ||
              c.status == 'approved' ||
              c.status == 'handover_pending' ||
              c.status == 'resolved' ||
              c.status == 'rejected' ||
              c.status == 'rejected_fake');
    }).map((c) => c.copyWith(clearHandoverOtp: true)).toList()
      // Ranked recommendation: highest match score first!
      ..sort((a, b) => b.matchScore.compareTo(a.matchScore));
  }

  @override
  Future<ClaimModel> approveClaim(String claimId) async {
    await _simulateDelay();
    final index = _claims.indexWhere((c) => c.id == claimId);
    if (index == -1) throw Exception('Claim not found');

    final claim = _claims[index];

    // Always generate a 6-digit handover OTP — every approved claim requires
    // physical verification regardless of item value.
    final String otp = (100000 + _random.nextInt(900000)).toString();

    final updatedClaim = claim.copyWith(
      status: 'handover_pending',
      handoverOtp: otp, // stored in the claim; never sent to the finder
    );
    _claims[index] = updatedClaim;

    // Auto-close every other open claim on this item
    for (int i = 0; i < _claims.length; i++) {
      if (i == index) continue;
      final other = _claims[i];
      if (other.itemId == claim.itemId &&
          !other.isRejected &&
          !other.isRejectedFake &&
          other.status != 'resolved') {
        _claims[i] = other.copyWith(
          status: 'rejected',
          rejectionReason: 'Closed: another claim was approved',
        );
      }
    }

    // Item also moves to handover_pending; it becomes resolved only after the
    // finder enters the correct code in confirmHandover.
    final itemIdx = _items.indexWhere((i) => i.id == claim.itemId);
    if (itemIdx != -1) {
      _items[itemIdx] = _items[itemIdx].copyWith(status: 'handover_pending');
    }

    // Finder receives the approved claim WITHOUT the OTP (security guarantee).
    return updatedClaim.copyWith(clearHandoverOtp: true);
  }

  @override
  Future<ClaimModel> rejectClaim(String claimId, {String? reason}) async {
    await _simulateDelay();
    final index = _claims.indexWhere((c) => c.id == claimId);
    if (index == -1) throw Exception('Claim not found');

    final updatedClaim = _claims[index].copyWith(
      status: 'rejected',
      rejectionReason: reason ?? 'Answers did not match verification details.',
    );
    _claims[index] = updatedClaim;
    return updatedClaim;
  }

  @override
  Future<ClaimModel> reportFake(String claimId, {String? reason}) async {
    await _simulateDelay();
    final index = _claims.indexWhere((c) => c.id == claimId);
    if (index == -1) throw Exception('Claim not found');

    final claim = _claims[index];
    final updatedClaim = claim.copyWith(
      status: 'rejected_fake',
      rejectionReason:
          reason ?? 'Reported as fraudulent or deceptive claim.',
    );
    _claims[index] = updatedClaim;

    // Dock claimant's trust score by 15 points
    final userIdx = _users.indexWhere((u) => u.id == claim.claimantId);
    if (userIdx != -1) {
      final currentScore = _users[userIdx].trustScore;
      _users[userIdx] = _users[userIdx].copyWith(
        trustScore: max(5, currentScore - 15),
      );
    }

    return updatedClaim;
  }

  @override
  Future<ClaimModel> confirmHandover(String claimId, String otp) async {
    await _simulateDelay();
    final index = _claims.indexWhere((c) => c.id == claimId);
    if (index == -1) throw Exception('Claim not found');

    final claim = _claims[index];
    final usedAttempts = _otpFailedAttempts[claimId] ?? 0;
    if (usedAttempts >= _maxOtpAttempts) {
      throw Exception(
        'Too many failed attempts (0 attempts left). Please contact campus admin.',
      );
    }
    if (claim.handoverOtp != null && claim.handoverOtp != otp.trim()) {
      final nextUsed = usedAttempts + 1;
      _otpFailedAttempts[claimId] = nextUsed;
      final left = _maxOtpAttempts - nextUsed;
      throw Exception(
        'Invalid 6-digit handover code. $left attempt${left == 1 ? '' : 's'} left.',
      );
    }
    _otpFailedAttempts.remove(claimId);

    final updatedClaim = claim.copyWith(status: 'resolved');
    _claims[index] = updatedClaim;

    // Update item status to resolved
    final itemIdx = _items.indexWhere((i) => i.id == claim.itemId);
    if (itemIdx != -1) {
      _items[itemIdx] = _items[itemIdx].copyWith(status: 'resolved');
    }

    // Reward both users trust points
    final finderIdx = _users.indexWhere((u) => u.id == _currentUser?.id);
    if (finderIdx != -1) {
      _users[finderIdx] = _users[finderIdx].copyWith(
        trustScore: min(100, _users[finderIdx].trustScore + 6),
        itemsReturned: _users[finderIdx].itemsReturned + 1,
      );
    }

    final claimantIdx = _users.indexWhere((u) => u.id == claim.claimantId);
    if (claimantIdx != -1) {
      _users[claimantIdx] = _users[claimantIdx].copyWith(
        trustScore: min(100, _users[claimantIdx].trustScore + 4),
        itemsRecovered: _users[claimantIdx].itemsRecovered + 1,
      );
    }

    return updatedClaim;
  }

  @override
  Future<ChatMessageModel> sendMessage(String claimId, String text) async {
    if (delayEnabled) {
      await Future.delayed(const Duration(milliseconds: 250));
    }
    final user = _currentUser ?? SeedData.userTerry;

    if (user.role == 'admin') {
      throw Exception('Campus administrators are reviewers only and cannot participate in direct chat.');
    }

    final msg = ChatMessageModel(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      claimId: claimId,
      senderId: user.id,
      senderName: user.name,
      text: text,
      timestamp: DateTime.now(),
    );

    _chatMessages.add(msg);
    return msg;
  }

  @override
  Future<List<ChatMessageModel>> getMessages(String claimId) async {
    if (delayEnabled) {
      await Future.delayed(const Duration(milliseconds: 200));
    }
    return _chatMessages
        .where((m) => m.claimId == claimId)
        .toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
  }

  // ── Admin-Only Methods ──────────────────────────────────────────────────────
  @override
  Future<List<ItemModel>> getPendingPosts({String? type}) async {
    await _simulateDelay();
    return _items.where((i) {
      final isPending = i.isPendingReview;
      if (!isPending) return false;
      if (type != null && type.isNotEmpty && i.type != type) return false;
      return true;
    }).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<ItemModel> approvePost(String itemId) async {
    await _simulateDelay();
    final index = _items.indexWhere((i) => i.id == itemId);
    if (index == -1) throw Exception('Item not found');

    final updated = _items[index].copyWith(status: 'active');
    _items[index] = updated;
    return updated;
  }

  @override
  Future<ItemModel> rejectPost(String itemId, String reason) async {
    await _simulateDelay();
    final index = _items.indexWhere((i) => i.id == itemId);
    if (index == -1) throw Exception('Item not found');

    final updated = _items[index].copyWith(
      status: 'rejected',
      rejectionReason: reason,
    );
    _items[index] = updated;
    return updated;
  }

  @override
  Future<List<ClaimModel>> getPendingClaims() async {
    await _simulateDelay();
    return _claims
        .where((c) => c.status == 'awaiting_admin')
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<ClaimModel> passClaim(String claimId) async {
    await _simulateDelay();
    final index = _claims.indexWhere((c) => c.id == claimId);
    if (index == -1) throw Exception('Claim not found');

    final updated = _claims[index].copyWith(status: 'passed_to_finder');
    _claims[index] = updated;
    return updated;
  }

  @override
  Future<ClaimModel> rejectClaimAdmin(String claimId, String reason) async {
    await _simulateDelay();
    final index = _claims.indexWhere((c) => c.id == claimId);
    if (index == -1) throw Exception('Claim not found');

    final updated = _claims[index].copyWith(
      status: 'rejected',
      rejectionReason: reason,
    );
    _claims[index] = updated;
    return updated;
  }

  @override
  Future<ClaimModel> rejectClaimAdminAsFake(
      String claimId, String reason) async {
    await _simulateDelay();
    final index = _claims.indexWhere((c) => c.id == claimId);
    if (index == -1) throw Exception('Claim not found');

    final claim = _claims[index];
    final updated = claim.copyWith(
      status: 'rejected_fake',
      rejectionReason: reason,
    );
    _claims[index] = updated;

    // Drop claimant's trust score
    final userIdx = _users.indexWhere((u) => u.id == claim.claimantId);
    if (userIdx != -1) {
      final current = _users[userIdx].trustScore;
      _users[userIdx] = _users[userIdx].copyWith(
        trustScore: max(5, current - 20),
      );
    }

    return updated;
  }

  // ── Lost-item finder-claim flow (Section 7) ──────────────────────────────
  @override
  Future<ClaimModel> submitFinderClaim({
    required String itemId,
    required String foundDescription,
  }) async {
    await _simulateDelay();
    final user = _currentUser ?? SeedData.userTerry;
    if (user.role == 'admin') {
      throw Exception('Campus administrators cannot submit finder claims.');
    }

    final item = _items.firstWhere(
      (i) => i.id == itemId,
      orElse: () => throw Exception('Item not found'),
    );
    if (!item.isLost || !item.isActive) {
      throw Exception('This report is not open for finder claims.');
    }
    if (item.posterId == user.id) {
      throw Exception('You cannot say you found your own lost item.');
    }
    final hasOpen = _claims.any((c) =>
        c.itemId == itemId &&
        c.claimantId == user.id &&
        (c.status == 'awaiting_admin' || c.status == 'passed_to_finder'));
    if (hasOpen) {
      throw Exception('You already sent a message for this report. It is under review.');
    }

    final newClaim = ClaimModel(
      id: 'finder_claim_${DateTime.now().millisecondsSinceEpoch}',
      itemId: itemId,
      itemTitle: item.title,
      itemCategory: item.category,
      claimantId: user.id,
      claimantName: user.name,
      claimantTrustScore: user.trustScore,
      answers: [foundDescription],
      finderAnswers: [item.description],
      matchScore: MatchScorer.score(
        finderAnswers: [item.description],
        claimantAnswers: [foundDescription],
        category: item.category,
      ).score,
      status: 'awaiting_admin',
      isHighValue: false, // finder claims never use the pickup-code flow
      isFinderClaim: true,
      createdAt: DateTime.now(),
    );

    _claims.insert(0, newClaim);
    return newClaim;
  }

  @override
  Future<ClaimModel> confirmFinderClaim({
    required String claimId,
    required bool isMine,
  }) async {
    await _simulateDelay();
    final index = _claims.indexWhere((c) => c.id == claimId);
    if (index == -1) throw Exception('Claim not found');

    final claim = _claims[index];

    final itemIdx = _items.indexWhere((i) => i.id == claim.itemId);
    if (itemIdx == -1) throw Exception('Item not found');
    if (_currentUser?.id != _items[itemIdx].posterId) {
      throw Exception('Only the owner of the lost report can answer this.');
    }
    if (claim.status != 'passed_to_finder') {
      throw Exception('This finder message is not waiting for your answer.');
    }

    if (isMine) {
      // Issue a 6-digit handover OTP — physical verification required before
      // the item is marked resolved.
      final otp = (100000 + _random.nextInt(900000)).toString();

      final updatedWithOtp = claim.copyWith(
        status: 'handover_pending',
        handoverOtp: otp, // stored in the claim; the finder (caller) never sees it
      );
      _claims[index] = updatedWithOtp;

      // Item also moves to handover_pending.
      _items[itemIdx] = _items[itemIdx].copyWith(status: 'handover_pending');

      // Close other pending finder messages for the same lost report.
      for (var i = 0; i < _claims.length; i++) {
        final other = _claims[i];
        if (other.id != claim.id &&
            other.itemId == claim.itemId &&
            (other.status == 'passed_to_finder' || other.status == 'awaiting_admin')) {
          _claims[i] = other.copyWith(
            status: 'rejected',
            rejectionReason: 'The owner is already arranging pickup with another finder.',
          );
        }
      }

      // Owner (caller) receives the claim WITHOUT the OTP — same guarantee as approveClaim.
      return updatedWithOtp.copyWith(clearHandoverOtp: true);
    } else {
      final updated = claim.copyWith(
        status: 'rejected',
        rejectionReason: 'Owner indicated this is not their item.',
      );
      _claims[index] = updated;
      return updated;
    }
  }

  // ── Review / Feedback section (Section 8) ────────────────────────────────
  @override
  Future<ReviewModel> submitReview({
    required String caseId,
    required String aboutUserId,
    required int rating,
    required String outcome,
    List<String> tags = const [],
    String comment = '',
  }) async {
    await _simulateDelay();
    final user = _currentUser ?? SeedData.userTerry;

    if (user.id == aboutUserId) {
      throw Exception('You cannot review yourself.');
    }

    final existing = _reviews.indexWhere((r) => r.caseId == caseId && r.authorId == user.id);
    if (existing != -1) {
      throw Exception('You have already submitted a review for this case.');
    }

    // Reviews are only for closed cases.
    final itemIdx = _items.indexWhere((i) => i.id == caseId);
    if (itemIdx != -1 && !_items[itemIdx].isResolved) {
      throw Exception('You can review a case once it has been returned.');
    }
    final category = itemIdx != -1 ? _items[itemIdx].category : 'other';
    final aboutIdx = _users.indexWhere((u) => u.id == aboutUserId);

    final review = ReviewModel(
      id: 'rev_${DateTime.now().millisecondsSinceEpoch}',
      caseId: caseId,
      itemCategory: category,
      authorId: user.id,
      authorName: user.name,
      aboutUserId: aboutUserId,
      aboutName: aboutIdx != -1 ? _users[aboutIdx].name : 'Student',
      rating: rating.clamp(1, 5),
      outcome: outcome,
      tags: tags,
      comment: comment.length > 280 ? comment.substring(0, 280) : comment,
      createdAt: DateTime.now(),
    );

    _reviews.insert(0, review);
    return review;
  }

  @override
  Future<List<ReviewModel>> getReviewsForUser(String userId) async {
    await _simulateDelay();
    return _reviews.where((r) => r.aboutUserId == userId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<List<ReviewModel>> getRecentReunions() async {
    await _simulateDelay();
    // Only positive reviews of successful reunions are shown publicly on Home.
    final list = _reviews
        .where((r) => r.outcome == 'Got my item back' && r.rating >= 4)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list.take(5).toList();
  }

  @override
  Future<List<ReviewModel>> getAllReviewsAdmin() async {
    await _simulateDelay();
    if (_currentUser?.role != 'admin') {
      throw Exception('Only campus administrators can see all reviews.');
    }
    final list = List<ReviewModel>.from(_reviews)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<bool> hasReviewedCase(String caseId) async {
    final user = _currentUser;
    if (user == null) return false;
    return _reviews.any((r) => r.caseId == caseId && r.authorId == user.id);
  }
}
