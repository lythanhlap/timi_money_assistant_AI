import 'package:flutter/material.dart';

class TranscriptEditor extends StatelessWidget {
  final TextEditingController controller;
  final bool enabled;
  final ValueChanged<String>? onChanged;

  const TranscriptEditor({
    super.key,
    required this.controller,
    this.enabled = true,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      minLines: 4,
      maxLines: 8,
      decoration: const InputDecoration(
        labelText: 'Transcript',
        hintText: 'VD: Hôm nay tôi ăn trưa hết 50 nghìn',
        border: OutlineInputBorder(),
      ),
      onChanged: onChanged,
    );
  }
}
