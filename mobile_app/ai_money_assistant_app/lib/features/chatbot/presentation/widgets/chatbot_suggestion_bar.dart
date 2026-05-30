import 'package:flutter/material.dart';

class ChatbotSuggestionBar extends StatelessWidget {
  const ChatbotSuggestionBar({
    super.key,
    required this.suggestions,
    required this.onTap,
  });

  final List<String> suggestions;
  final Future<void> Function(String text) onTap;

  @override
  Widget build(BuildContext context) {
    if (suggestions.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 46,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        scrollDirection: Axis.horizontal,
        itemCount: suggestions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final text = suggestions[index];

          return ActionChip(
            label: Text(text),
            onPressed: () => onTap(text),
          );
        },
      ),
    );
  }
}
