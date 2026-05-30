import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/models/chatbot_message_model.dart';
import '../providers/chatbot_provider.dart';
import '../widgets/chatbot_input_bar.dart';
import '../widgets/chatbot_message_bubble.dart';
import '../widgets/chatbot_suggestion_bar.dart';

class ChatbotScreen extends ConsumerStatefulWidget {
  const ChatbotScreen({super.key});

  @override
  ConsumerState<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends ConsumerState<ChatbotScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      await ref.read(chatbotProvider.notifier).fetchMessages();
      _scrollToBottom();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 120), () {
      if (!_scrollController.hasClients) return;

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    });
  }

  ChatbotMessageModel? _lastAssistant(List<ChatbotMessageModel> messages) {
    for (final message in messages.reversed) {
      if (!message.isUser) return message;
    }

    return null;
  }

  Future<void> _clearMessages() async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title:  Text(l10n.clearChatHistory), // Xóa lịch sử chat
          content: Text(
            l10n.confirmClearChatHistory, // Xác nhận xóa lịch sử chat
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child:  Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child:  Text(l10n.delete),
            ),
          ],
        );
      },
    ) ??
        false;

    if (!ok) return;

    await ref.read(chatbotProvider.notifier).clearMessages();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(chatbotProvider);
    final lastAssistant = _lastAssistant(state.messages);
    final suggestions = lastAssistant?.suggestions ??
         [
          l10n.questionMonthlySpending, //Tháng này tôi chi tiêu thế nào
          l10n.questionTopCategory,
          l10n.questionSavingAdvice,
        ];

    ref.listen(chatbotProvider, (previous, next) {
      if (previous?.messages.length != next.messages.length) {
        _scrollToBottom();
      }

      if (next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.errorMessage!)),
        );
      }
    });

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text(l10n.assistantTitle),
        actions: [
          IconButton(
            onPressed: state.messages.isEmpty ? null : _clearMessages,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : state.messages.isEmpty
                ? _EmptyChatView(
              onExampleTap: (text) async {
                await ref
                    .read(chatbotProvider.notifier)
                    .sendMessage(text);
              },
            )
                : ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              itemCount:
              state.messages.length + (state.isSending ? 1 : 0),
              itemBuilder: (context, index) {
                if (index >= state.messages.length) {
                  return const _TypingBubble();
                }

                return ChatbotMessageBubble(
                  message: state.messages[index],
                );
              },
            ),
          ),
          if (!state.isSending)
            ChatbotSuggestionBar(
              suggestions: suggestions,
              onTap: (text) async {
                await ref.read(chatbotProvider.notifier).sendMessage(text);
              },
            ),
          ChatbotInputBar(
            isSending: state.isSending,
            onSend: (text) async {
              await ref.read(chatbotProvider.notifier).sendMessage(text);
            },
          ),
        ],
      ),
    );
  }
}

class _EmptyChatView extends StatelessWidget {
  const _EmptyChatView({
    required this.onExampleTap,
  });

  final Future<void> Function(String text) onExampleTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final examples = [
      // 'Tháng này tôi chi tiêu thế nào?',
      // 'Danh mục nào tôi đang chi nhiều nhất?',
      // 'Tôi nên tiết kiệm khoản nào?',
      // 'Ngân sách của tôi có ổn không?',
      l10n.questionMonthlySpending,
      l10n.questionTopCategory,
      l10n.questionSavingAdvice,
      l10n.questionBudgetOk,
    ];

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(
                Icons.savings,
                size: 38,
                color: Colors.amberAccent,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.personalFinanceAssistant,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              // 'Mình có thể giúp bạn xem chi tiêu, ngân sách, số dư và gợi ý tiết kiệm.',
              l10n.assistantIntro,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: examples.map((text) {
                return ActionChip(
                  label: Text(text),
                  onPressed: () => onExampleTap(text),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(18).copyWith(
            bottomLeft: const Radius.circular(4),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 10),
            Text(l10n.typing), // Đang trả lời...
          ],
        ),
      ),
    );
  }
}
