import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/currency_helper.dart';
import '../../../../shared/widgets/app_loader.dart';
import '../providers/voice_history_provider.dart';

class VoiceDetailScreen extends ConsumerStatefulWidget {
  final int voiceInputId;

  const VoiceDetailScreen({
    super.key,
    required this.voiceInputId,
  });

  @override
  ConsumerState<VoiceDetailScreen> createState() => _VoiceDetailScreenState();
}

class _VoiceDetailScreenState extends ConsumerState<VoiceDetailScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(voiceHistoryProvider.notifier).fetchDetail(widget.voiceInputId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(voiceHistoryProvider);
    final item = state.detail;
    final ai = item?.aiResult;

    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết voice input')),
      body: Builder(
        builder: (context) {
          if (state.isLoading && item == null) return const AppLoader();

          if (state.errorMessage != null && item == null) {
            return _ErrorState(
              message: state.errorMessage!,
              onRetry: () => ref
                  .read(voiceHistoryProvider.notifier)
                  .fetchDetail(widget.voiceInputId),
            );
          }

          if (item == null) return const SizedBox.shrink();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Transcript',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 6),
              Text(item.transcript ?? ''),
              const SizedBox(height: 20),
              if (ai != null) ...[
                _InfoRow(label: 'Tiêu đề', value: ai.suggestedTitle),
                _InfoRow(label: 'Số tiền', value: CurrencyHelper.formatVnd(ai.amount)),
                _InfoRow(label: 'Loại', value: ai.suggestedType),
                _InfoRow(label: 'Danh mục AI gợi ý', value: ai.suggestedCategoryName),
                _InfoRow(label: 'Ngày', value: ai.transactionDate ?? '-'),
                _InfoRow(label: 'Ghi chú', value: ai.note ?? '-'),
              ],
              const Divider(height: 28),
              _InfoRow(
                label: 'Trạng thái',
                value: item.transactionId == null ? 'Chưa tạo giao dịch' : 'Đã tạo giao dịch',
              ),
              if (item.transactionTitle != null)
                _InfoRow(label: 'Giao dịch', value: item.transactionTitle!),
            ],
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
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
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, size: 42),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRetry, child: const Text('Thử lại')),
          ],
        ),
      ),
    );
  }
}
