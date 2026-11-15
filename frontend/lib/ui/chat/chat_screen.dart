// lib/ui/chat/chat_screen.dart
//
// CHAT SCREEN — ORDERED MOBILE SECTIONS:
// 1. Safety Notice: Campus exchange reminders
// 2. Chat Thread: Scrollable bubbles and bottom text composer

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/section_panel.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';

class ChatScreen extends StatefulWidget {
  final String claimId;
  final String recipientName;

  const ChatScreen({
    super.key,
    required this.claimId,
    required this.recipientName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChatProvider>().loadMessages(widget.claimId);
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    HapticFeedback.lightImpact();
    context.read<ChatProvider>().sendMessage(widget.claimId, text);
    _messageController.clear();

    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatProvider>();
    final messages = chat.messagesFor(widget.claimId);
    final currentUserId = context.watch<AuthProvider>().currentUser?.id;
    final isDark = context.isDarkMode;
    final p = context.palette;
    final t = context.text;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(widget.recipientName, style: t.h3),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(CupertinoIcons.arrow_left),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // ── SECTION 1: SAFETY REMINDER ───────────────────────────────
          SectionPanel(
            title: 'Campus Safe Meeting Spot',
            subtitle:
                'Meet in well-lit public campus locations (e.g. Student Center, Library).',
            icon: CupertinoIcons.shield_lefthalf_fill,
            revealIndex: 0,
            child: const SizedBox.shrink(),
          ),

          // ── SECTION 2: CHAT THREAD ───────────────────────────────────
          Expanded(
            child: messages.isEmpty
                ? Center(
                    child: Text('No messages yet. Say hello!',
                        style: t.smallMuted),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final msg = messages[index];
                      final isMe = msg.senderId == currentUserId;

                      return Align(
                        alignment: isMe
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          constraints: BoxConstraints(
                            maxWidth:
                                MediaQuery.sizeOf(context).width * 0.75,
                          ),
                          decoration: BoxDecoration(
                            color: isMe
                                ? AppColors.navy
                                : (isDark
                                    ? AppColors.navyRaised
                                    : AppColors.creamSurface),
                            borderRadius: BorderRadius.circular(16).copyWith(
                              bottomRight: isMe ? const Radius.circular(2) : null,
                              bottomLeft: !isMe ? const Radius.circular(2) : null,
                            ),
                            border: Border.all(
                              color: isMe ? Colors.transparent : p.hairline,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: isMe
                                ? CrossAxisAlignment.end
                                : CrossAxisAlignment.start,
                            children: [
                              Text(
                                msg.text,
                                style: isMe
                                    ? t.bodyStrong.copyWith(
                                        color: AppColors.cream)
                                    : t.body,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                DateFormat('h:mm a').format(msg.timestamp),
                                style: isMe
                                    ? t.captionDim.copyWith(
                                        color: AppColors.cream
                                            .withValues(alpha: 0.7),
                                        fontSize: 10,
                                      )
                                    : t.smallMuted.copyWith(fontSize: 10),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // Chat Input Composer
          SafeArea(
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              decoration: BoxDecoration(
                color: isDark ? AppColors.navyDeep : AppColors.creamSurface,
                border: Border(top: BorderSide(color: p.hairline)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color:
                            isDark ? AppColors.navyRaised : AppColors.creamRow,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: p.hairline),
                      ),
                      child: TextField(
                        controller: _messageController,
                        style: t.body,
                        decoration: InputDecoration(
                          hintText: 'Type a message...',
                          hintStyle: t.smallMuted,
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(44, 44),
                    color: AppColors.navy,
                    borderRadius: BorderRadius.circular(22),
                    onPressed: _sendMessage,
                    child: const Icon(
                      CupertinoIcons.arrow_up,
                      color: AppColors.cream,
                      size: 20,
                    ),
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
