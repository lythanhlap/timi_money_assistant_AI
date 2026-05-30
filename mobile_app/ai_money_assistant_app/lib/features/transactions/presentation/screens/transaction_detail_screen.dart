import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/currency_helper.dart';
import '../../../../core/utils/date_time_helper.dart';
import '../../../../core/utils/icon_color_helper.dart';
import '../../../../shared/widgets/transaction_type_badge.dart';
import '../../data/models/transaction_model.dart';
import '../providers/transaction_form_provider.dart';

class TransactionDetailScreen extends ConsumerWidget {
  const TransactionDetailScreen({
    super.key,
    required this.transaction,
  });

  final TransactionModel transaction;

  Future<void> _confirmDelete(
      BuildContext context,
      WidgetRef ref,
      ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa giao dịch'),
        content: Text(
          'Bạn có chắc muốn xóa giao dịch "${transaction.title}" không?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    ) ??
        false;

    if (!ok) return;

    final success =
    await ref.read(transactionFormProvider.notifier).delete(transaction.id);

    if (!context.mounted) return;

    final state = ref.read(transactionFormProvider);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? (state.successMessage ?? 'Xóa thành công')
              : (state.errorMessage ?? 'Xóa thất bại'),
        ),
      ),
    );

    if (success) {
      context.pop(true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isIncome = transaction.type == 'income';
    final color = transaction.categoryColor != null
        ? IconColorHelper.hexToColor(transaction.categoryColor)
        : (isIncome ? Colors.green : Colors.deepOrange);
    final icon = IconColorHelper.stringToIconData(transaction.categoryIcon);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết giao dịch'),
        actions: [
          IconButton(
            onPressed: () async {
              final result = await context.push(
                '/transactions/edit',
                extra: transaction,
              );
              if (!context.mounted) return;
              if (result == true) {
                context.pop(true);
              }
            },
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            onPressed: () => _confirmDelete(context, ref),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: color.withValues(alpha: 0.15),
                    child: Icon(icon, color: color, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          transaction.title,
                          style:
                          Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${isIncome ? '+' : '-'}${CurrencyHelper.formatVnd(transaction.amount)}',
                          style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color:
                            isIncome ? Colors.green.shade700 : Colors.deepOrange,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        TransactionTypeBadge(type: transaction.type),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  title: const Text('Danh mục'),
                  subtitle: Text(transaction.categoryName ?? 'Chưa có danh mục'),
                ),
                ListTile(
                  title: const Text('Ngày giao dịch'),
                  subtitle: Text(
                    DateTimeHelper.formatTransactionDateTime(
                      transaction.transactionDate,
                    ),
                  ),
                ),
                ListTile(
                  title: const Text('Phương thức nhập'),
                  subtitle: Text(transaction.inputMethod),
                ),
                if (transaction.note != null &&
                    transaction.note!.trim().isNotEmpty)
                  ListTile(
                    title: const Text('Ghi chú'),
                    subtitle: Text(transaction.note!),
                  ),
              ],
            ),
          ),
          // receipt img
          if (transaction.inputMethod == 'receipt' &&
              transaction.receiptImageUrl != null &&
              transaction.receiptImageUrl!.trim().isNotEmpty) ...[
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: 0.7,
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const ListTile(
                        leading: Icon(Icons.receipt_long_outlined),
                        title: Text('Ảnh hóa đơn'),
                      ),
                      GestureDetector(
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (_) => Dialog(
                              insetPadding: const EdgeInsets.all(16),
                              child: InteractiveViewer(
                                child: Image.network(
                                  transaction.receiptImageUrl!,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          );
                        },
                        child: AspectRatio(
                          aspectRatio: 16 / 10,
                          child: Image.network(
                            transaction.receiptImageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Center(
                              child: Text('Không tải được ảnh hóa đơn'),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}