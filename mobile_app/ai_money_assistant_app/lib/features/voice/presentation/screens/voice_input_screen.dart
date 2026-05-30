import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/app_button.dart';
import '../providers/voice_input_provider.dart';
import '../widgets/transcript_editor.dart';
import '../widgets/voice_record_button.dart';

class VoiceInputScreen extends ConsumerStatefulWidget {
  const VoiceInputScreen({super.key});

  @override
  ConsumerState<VoiceInputScreen> createState() => _VoiceInputScreenState();
}

class _VoiceInputScreenState extends ConsumerState<VoiceInputScreen> {
  final _transcriptController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(voiceInputProvider.notifier).clear());
  }

  @override
  void dispose() {
    _transcriptController.dispose();
    super.dispose();
  }

  void _setTranscript(String value) {
    _transcriptController.text = value;
    _transcriptController.selection = TextSelection.fromPosition(
      TextPosition(offset: _transcriptController.text.length),
    );
    ref.read(voiceInputProvider.notifier).setTranscript(value);
  }

  Future<void> _parse() async {
    final result = ref.read(voiceInputProvider.notifier).parse();
    if (!mounted || result == null) return;

    context.push('/voice/confirm', extra: result);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(voiceInputProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nhập bằng giọng nói'),
        actions: [
          IconButton(
            onPressed: () => context.push('/voice/history'),
            icon: const Icon(Icons.history_rounded),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Nói giao dịch của bạn',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              'Ví dụ: “Hôm nay tôi ăn trưa hết 50 nghìn” hoặc “Nhận lương 10 triệu”.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            TranscriptEditor(
              controller: _transcriptController,
              enabled: !state.isParsing,
              onChanged: ref.read(voiceInputProvider.notifier).setTranscript,
            ),
            const SizedBox(height: 12),
            VoiceRecordButton(
              onTranscriptChanged: _setTranscript,
            ),
            if (state.errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                state.errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 20),
            AppButton(
              text: 'Phân tích',
              icon: Icons.auto_awesome_rounded,
              isLoading: state.isParsing,
              onPressed: state.isParsing ? null : _parse,
            ),
          ],
        ),
      ),
    );
  }
}
