import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/currency_helper.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/chatbot_message_model.dart';

class ChatbotMessageBubble extends StatelessWidget {
  const ChatbotMessageBubble({
    super.key,
    required this.message,
  });

  final ChatbotMessageModel message;

  void _handleCardTap(BuildContext context, Map<String, dynamic> card) {
    final action = card['action'];
    if (action is! Map) return;

    final type = action['type']?.toString();
    final params = action['params'];
    final extra = params is Map ? Map<String, dynamic>.from(params) : null;

    if (type == 'open_transactions') {
      context.push('/transactions', extra: extra);
      return;
    }

    if (type == 'open_budgets') {
      context.push('/budgets');
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.84,
        ),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: isUser
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.surface,
          border: isUser
              ? null
              : Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          boxShadow: isUser
              ? null
              : [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
          borderRadius: BorderRadius.circular(18).copyWith(
            bottomRight: isUser ? const Radius.circular(4) : null,
            bottomLeft: isUser ? null : const Radius.circular(4),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MarkdownBody(
              data: message.content,
              styleSheet: MarkdownStyleSheet(
                p: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isUser ? Colors.white : null,
                ),
                strong: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isUser ? Colors.white : null,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (!isUser && message.cards.isNotEmpty) ...[
              const SizedBox(height: 12),
              ...message.cards.map(
                    (card) => _ChatbotInsightCard(
                  card: card,
                  onTap: () => _handleCardTap(context, card),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ChatbotInsightCard extends StatelessWidget {
  const _ChatbotInsightCard({
    required this.card,
    required this.onTap,
  });

  final Map<String, dynamic> card;
  final VoidCallback onTap;

  Color _color(BuildContext context) {
    final type = card['type']?.toString();

    if (type == 'monthly_summary') return Colors.deepOrange;
    if (type == 'top_category') return Theme.of(context).colorScheme.primary;
    if (type == 'budget') return Colors.amber.shade800;

    return Theme.of(context).colorScheme.primary;
  }

  IconData _icon() {
    final type = card['type']?.toString();

    if (type == 'monthly_summary') return Icons.receipt_long_outlined;
    if (type == 'top_category') return Icons.pie_chart_outline_rounded;
    if (type == 'budget') return Icons.savings_outlined;

    return Icons.insights_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final color = _color(context);
    final action = card['action'];
    final l10n = AppLocalizations.of(context)!;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.09),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.16)),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(_icon(), color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    card['title']?.toString() ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    card['value']?.toString() ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    card['subtitle']?.toString() ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              action is Map ? action['label']?.toString() ?? l10n.open : l10n.open,  // Mở
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: color),
          ],
        ),
      ),
    );
  }
}
