import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/app_loader.dart';
import '../providers/voice_history_provider.dart';
import '../widgets/voice_result_card.dart';

class VoiceHistoryScreen extends ConsumerStatefulWidget {
  const VoiceHistoryScreen({super.key});

  @override
  ConsumerState<VoiceHistoryScreen> createState() => _VoiceHistoryScreenState();
}

class _VoiceHistoryScreenState extends ConsumerState<VoiceHistoryScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(voiceHistoryProvider.notifier).fetchHistory());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(voiceHistoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Lịch sử giọng nói')),
      body: RefreshIndicator(
        onRefresh: () => ref.read(voiceHistoryProvider.notifier).fetchHistory(),
        child: Builder(
          builder: (context) {
            if (state.isLoading && state.items.isEmpty) {
              return const AppLoader();
            }

            if (state.errorMessage != null && state.items.isEmpty) {
              return _ErrorState(
                message: state.errorMessage!,
                onRetry: () => ref.read(voiceHistoryProvider.notifier).fetchHistory(),
              );
            }

            if (state.items.isEmpty) {
              return const _EmptyState();
            }

            return ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: state.items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = state.items[index];
                return VoiceResultCard(
                  voiceInput: item,
                  onTap: () => context.push('/voice/detail', extra: item.id),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Icon(Icons.error_outline_rounded, size: 42),
        const SizedBox(height: 12),
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        OutlinedButton(onPressed: onRetry, child: const Text('Thử lại')),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: const [
        Icon(Icons.mic_none_rounded, size: 42),
        SizedBox(height: 12),
        Text('Chưa có voice input', textAlign: TextAlign.center),
        SizedBox(height: 6),
        Text(
          'Các lần nhập bằng giọng nói sẽ xuất hiện tại đây.',
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
