// lib/features/help/help_bot_sheet.dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import 'coach_tour.dart';
import 'help_bot_engine.dart';

class _ChatMessage {
  final String text;
  final bool isUser;
  final List<BotAction> actions;

  _ChatMessage({
    required this.text,
    required this.isUser,
    this.actions = const [],
  });
}

class HelpBotSheet extends StatefulWidget {
  final HelpContext contextData;
  final void Function(String actionId)? onAction;

  const HelpBotSheet({
    super.key,
    required this.contextData,
    this.onAction,
  });

  static Future<void> show(
    BuildContext context, {
    required HelpContext contextData,
    void Function(String actionId)? onAction,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => HelpBotSheet(
        contextData: contextData,
        onAction: onAction,
      ),
    );
  }

  @override
  State<HelpBotSheet> createState() => _HelpBotSheetState();
}

class _HelpBotSheetState extends State<HelpBotSheet> {
  final HelpBotEngine _engine = LocalHelpBotEngine();
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [];
  List<String> _quickReplies = LocalHelpBotEngine.defaultQuickReplies;
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    _messages.add(
      _ChatMessage(
        text:
            'Hi there! I am your UnLost campus assistant. How can I help you find or report items today?',
        isUser: false,
      ),
    );
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage(String text) async {
    final query = text.trim();
    if (query.isEmpty) return;

    _inputController.clear();
    setState(() {
      _messages.add(_ChatMessage(text: query, isUser: true));
      _isTyping = true;
    });

    _scrollToBottom();

    final reply = await _engine.reply(query, widget.contextData);

    if (mounted) {
      setState(() {
        _isTyping = false;
        _messages.add(
          _ChatMessage(
            text: reply.text,
            isUser: false,
            actions: reply.actions,
          ),
        );
        _quickReplies = reply.quickReplies;
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final isDark = p.isDark;
    final cardBg = isDark ? AppColors.darkCard : AppColors.white;
    final border = p.hairline;
    final botAccent = isDark ? AppColors.mint : AppColors.mintInk;
    final actionAccent = AppColors.mint;

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Column(
        children: [
          // Drag handle & Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 16, 16),
            child: Column(
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: p.textFaint.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: botAccent.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        CupertinoIcons.question_circle,
                        color: botAccent,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('UnLost campus guide', style: t.h3),
                          const SizedBox(height: 4),
                          Text('AUTOMATED ASSISTANT', style: t.eyebrow),
                        ],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        final parentCtx = Navigator.of(context).context;
                        Navigator.of(context).pop();
                        TourController.start(
                          parentCtx,
                          isAdmin: widget.contextData.role == 'admin',
                        );
                      },
                      icon: const Icon(CupertinoIcons.compass, size: 16),
                      label: Text('Replay tour', style: t.smallStrong),
                    ),
                    IconButton(
                      icon: Icon(CupertinoIcons.clear, color: p.textDim, size: 20),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Divider(color: border, height: 1),

          // Message history
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              itemCount: _messages.length,
              itemBuilder: (context, idx) {
                final msg = _messages[idx];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Align(
                    alignment:
                        msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.78,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: msg.isUser
                            ? (isDark ? botAccent : AppColors.mintInk)
                            : (isDark ? AppColors.indigo : AppColors.lavenderSoft),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: msg.isUser ? Colors.transparent : border,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            msg.text,
                            style: t.body.copyWith(
                              color: msg.isUser
                                  ? (isDark ? AppColors.onMint : AppColors.white)
                                  : p.text,
                            ),
                          ),
                          if (msg.actions.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: msg.actions.map((act) {
                                return ElevatedButton.icon(
                                  icon: const Icon(
                                    CupertinoIcons.arrow_right_circle,
                                    size: 16,
                                  ),
                                  label: Text(act.label, style: t.smallStrong.copyWith(color: AppColors.onMint)),
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    backgroundColor: actionAccent,
                                    foregroundColor: AppColors.onMint,
                                  ),
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                    widget.onAction?.call(act.actionId);
                                  },
                                );
                              }).toList(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Typing indicator
          if (_isTyping)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'UNLOST IS TYPING...',
                  style: t.eyebrow.copyWith(color: botAccent),
                ),
              ),
            ),

          // Quick-reply chips
          if (_quickReplies.isNotEmpty)
            Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _quickReplies.length,
                separatorBuilder: (context, i) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  final reply = _quickReplies[idx];
                  return ActionChip(
                    label: Text(reply.toUpperCase()),
                    labelStyle: t.eyebrow,
                    backgroundColor: isDark ? AppColors.indigo : AppColors.lavenderSoft,
                    side: BorderSide(color: border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    onPressed: () => _sendMessage(reply),
                  );
                },
              ),
            ),
          const SizedBox(height: 8),

          // Input Bar
          SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                8,
                16,
                MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _inputController,
                      onSubmitted: _sendMessage,
                      style: t.body,
                      decoration: InputDecoration(
                        hintText: 'Ask how claims, pickup codes, or posts work...',
                        hintStyle: t.smallMuted,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: actionAccent,
                      foregroundColor: AppColors.onMint,
                    ),
                    icon: const Icon(CupertinoIcons.arrow_up, size: 20),
                    onPressed: () => _sendMessage(_inputController.text),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
