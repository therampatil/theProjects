import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/nez_colors.dart';
import '../../core/theme/nez_typography.dart';
import '../services/api_client.dart';
import '../services/api_routes.dart';

// ──────────────────────────────────────────────────────────────────────────────
// NewsAiChatSheet
//
// A bottom-sheet chatbot that lets the user discuss a specific article with AI.
// Opened via showNewsAiChat() helper function.
// ──────────────────────────────────────────────────────────────────────────────

/// Opens the AI chat bottom sheet for the given article.
void showNewsAiChat(
  BuildContext context, {
  required int articleId,
  required String articleTitle,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (_) => NewsAiChatSheet(
      articleId: articleId,
      articleTitle: articleTitle,
    ),
  );
}

// ── Data model ────────────────────────────────────────────────────────────────

class _ChatMsg {
  _ChatMsg({required this.role, required this.content});
  final String role; // "user" | "assistant"
  final String content;
}

// ── Widget ────────────────────────────────────────────────────────────────────

class NewsAiChatSheet extends ConsumerStatefulWidget {
  const NewsAiChatSheet({
    required this.articleId,
    required this.articleTitle,
    super.key,
  });

  final int articleId;
  final String articleTitle;

  @override
  ConsumerState<NewsAiChatSheet> createState() => _NewsAiChatSheetState();
}

class _NewsAiChatSheetState extends ConsumerState<NewsAiChatSheet>
    with SingleTickerProviderStateMixin {
  final TextEditingController _inputCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  final List<_ChatMsg> _messages = [];
  bool _isLoading = false;
  late final AnimationController _dotController;

  @override
  void initState() {
    super.initState();
    _dotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _dotController.dispose();
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send() async {
    final text = _inputCtrl.text.trim();
    if (text.isEmpty || _isLoading) return;

    HapticFeedback.lightImpact();
    _inputCtrl.clear();

    setState(() {
      _messages.add(_ChatMsg(role: 'user', content: text));
      _isLoading = true;
    });
    _scrollToBottom();

    try {
      final apiClient = ref.read(apiClientProvider);
      final history = _messages
          .where((m) => m.role != 'user' || m.content != text)
          .map((m) => {'role': m.role, 'content': m.content})
          .toList();

      final resp = await apiClient.client.post<Map<String, dynamic>>(
        ApiRoutes.chatForArticle(widget.articleId),
        data: {
          'message': text,
          'history': history,
          'title': widget.articleTitle,
        },
      );

      final reply =
          (resp.data?['reply'] as String?) ?? 'Sorry, I couldn\'t respond.';

      setState(() {
        _messages.add(_ChatMsg(role: 'assistant', content: reply));
        _isLoading = false;
      });
    } catch (_) {
      setState(() {
        _messages.add(_ChatMsg(
          role: 'assistant',
          content:
              'I\'m having trouble connecting right now. Please try again.',
        ));
        _isLoading = false;
      });
    }
    _scrollToBottom();
  }

  void _fillQuestionAndSend(String q) {
    _inputCtrl.text = q;
    _send();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.45,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, scrollController) => _SheetBody(
        scrollController: scrollController,
        articleTitle: widget.articleTitle,
        messages: _messages,
        isLoading: _isLoading,
        dotController: _dotController,
        scrollCtrl: _scrollCtrl,
        inputCtrl: _inputCtrl,
        bottomInset: bottom,
        onSend: _send,
        onTapQuestion: _fillQuestionAndSend,
      ),
    );
  }
}

// ── Sheet body (separated for readability) ───────────────────────────────────

class _SheetBody extends StatelessWidget {
  const _SheetBody({
    required this.scrollController,
    required this.articleTitle,
    required this.messages,
    required this.isLoading,
    required this.dotController,
    required this.scrollCtrl,
    required this.inputCtrl,
    required this.bottomInset,
    required this.onSend,
    required this.onTapQuestion,
  });

  final ScrollController scrollController;
  final String articleTitle;
  final List<_ChatMsg> messages;
  final bool isLoading;
  final AnimationController dotController;
  final ScrollController scrollCtrl;
  final TextEditingController inputCtrl;
  final double bottomInset;
  final VoidCallback onSend;
  final Function(String) onTapQuestion;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.colors.canvas,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        children: [
          // ── Drag handle ─────────────────────────────────────────────────
          SizedBox(height: 12),
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: context.colors.strokeLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          SizedBox(height: 14),

          // ── Header ──────────────────────────────────────────────────────
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: context.colors.lavender,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: context.colors.strokeInk, width: 1.5),
                  ),
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Nez AI Assistant',
                        style: NezTextStyle.displayLarge(
                          fontSize: 18,
                        ).copyWith(height: 1.1),
                      ),
                      SizedBox(height: 3),
                      Text(
                        articleTitle,
                        style: NezTextStyle.bodySmall(
                          color: context.colors.muted,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: context.colors.card,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: context.colors.strokeLight, width: 1.5),
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: context.colors.muted,
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 16),
          Divider(
            color: context.colors.strokeLight,
            height: 1,
            thickness: 1,
          ),

          // ── Message list ─────────────────────────────────────────────────
          Expanded(
            child: messages.isEmpty
                ? _EmptyState(articleTitle: articleTitle, onTapQuestion: onTapQuestion)
                : ListView.builder(
                    controller: scrollCtrl,
                    padding: EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                    itemCount: messages.length + (isLoading ? 1 : 0),
                    itemBuilder: (_, i) {
                      if (i == messages.length) {
                        return _TypingIndicator(controller: dotController);
                      }
                      final msg = messages[i];
                      return _MessageBubble(msg: msg);
                    },
                  ),
          ),

          // ── Input bar ────────────────────────────────────────────────────
          Container(
            decoration: BoxDecoration(
              color: context.colors.canvas,
              border: Border(top: BorderSide(color: context.colors.strokeLight, width: 1.5)),
            ),
            padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottomInset),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: context.colors.card,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                          color: context.colors.strokeLight, width: 1.5),
                    ),
                    child: TextField(
                      controller: inputCtrl,
                      style: NezTextStyle.body(
                              color: context.colors.ink, fontSize: 15)
                          .copyWith(height: 1.4),
                      decoration: InputDecoration(
                        hintText: 'Ask anything about this article…',
                        hintStyle: NezTextStyle.body(
                          color: context.colors.muted,
                          fontSize: 15,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                            horizontal: 20, vertical: 14),
                      ),
                      cursorColor: context.colors.lavender,
                      maxLines: 4,
                      minLines: 1,
                      textCapitalization: TextCapitalization.sentences,
                      onSubmitted: (_) => onSend(),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                GestureDetector(
                  onTap: onSend,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: context.colors.coral,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: context.colors.strokeInk, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: context.colors.coralGlow,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.articleTitle, required this.onTapQuestion});
  final String articleTitle;
  final Function(String) onTapQuestion;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: context.colors.lavender,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: context.colors.strokeInk, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: context.colors.lavenderGlow,
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Icon(
              Icons.auto_awesome_rounded,
              color: Colors.white,
              size: 32,
            ),
          ),
          SizedBox(height: 20),
          Text(
            'Ask me anything about this article',
            style: NezTextStyle.displayLarge(
              fontSize: 22,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 10),
          Text(
            'I\'m trained on the article context and can help you understand it deeper.',
            style: NezTextStyle.body(
              color: context.colors.muted,
              fontSize: 14,
            ).copyWith(height: 1.4),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 32),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              'What happened?',
              'Why does this matter?',
              'Explain the impact',
              'Give me background context',
            ]
                .map((q) => GestureDetector(
                      onTap: () => onTapQuestion(q),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: context.colors.card,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: context.colors.strokeLight,
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          q,
                          style: NezTextStyle.body(
                            color: context.colors.ink,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}

// ── Message bubble ────────────────────────────────────────────────────────────

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.msg});
  final _ChatMsg msg;

  @override
  Widget build(BuildContext context) {
    final isUser = msg.role == 'user';
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 6),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.82,
        ),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isUser ? context.colors.yellow : context.colors.card,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
            bottomLeft: isUser
                ? Radius.circular(20)
                : Radius.circular(6),
            bottomRight: isUser
                ? Radius.circular(6)
                : Radius.circular(20),
          ),
          border: Border.all(
              color: isUser ? context.colors.strokeInk : context.colors.strokeLight,
              width: 1.5),
        ),
        child: Text(
          msg.content,
          style: NezTextStyle.body(
            color: isUser ? const Color(0xFF1A1A2E) : context.colors.ink, 
            fontSize: 15,
          ).copyWith(height: 1.5),
        ),
      ),
    );
  }
}

// ── Typing indicator (animated dots) ─────────────────────────────────────────

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator({required this.controller});
  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 6),
        padding: EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: context.colors.card,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
            bottomLeft: Radius.circular(6),
            bottomRight: Radius.circular(20),
          ),
          border: Border.all(color: context.colors.strokeLight, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            return AnimatedBuilder(
              animation: controller,
              builder: (_, _) {
                final phase = (controller.value - i * 0.15).clamp(0.0, 1.0);
                final focus = 1.0 - (phase - 0.5).abs() * 2;
                return Container(
                  margin: EdgeInsets.symmetric(horizontal: 3),
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: context.colors.ink.withValues(
                        alpha: (0.2 + 0.8 * focus).clamp(0.2, 1.0)),
                    shape: BoxShape.circle,
                  ),
                );
              },
            );
          }),
        ),
      ),
    );
  }
}
