import 'package:flutter/material.dart';

import '../../../../core/utils/currency_helper.dart';
import '../../data/models/voice_input_model.dart';

class VoiceResultCard extends StatelessWidget {
  final VoiceInputModel voiceInput;
  final VoidCallback? onTap;

  const VoiceResultCard({
    super.key,
    required this.voiceInput,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ai = voiceInput.aiResult;

    return Card(
      child: ListTile(
        onTap: onTap,
        leading: const CircleAvatar(child: Icon(Icons.mic_none_rounded)),
        title: Text(ai?.suggestedTitle ?? voiceInput.transcript ?? 'Voice input'),
        subtitle: Text(
          ai == null
              ? (voiceInput.transcript ?? '')
              : '${ai.suggestedCategoryName} • ${ai.note ?? voiceInput.transcript ?? ''}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: ai == null
            ? null
            : Text(
                CurrencyHelper.formatVnd(ai.amount),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
      ),
    );
  }
}
