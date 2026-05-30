import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/date_time_helper.dart';
import '../../data/models/transaction_model.dart';
import '../../data/models/update_transaction_request.dart';
import '../../../categories/presentation/providers/category_provider.dart';
import '../providers/transaction_form_provider.dart';
import '../widgets/transaction_form.dart';

class EditTransactionScreen extends ConsumerWidget {
  const EditTransactionScreen({
    super.key,
    required this.transaction,
  });

  final TransactionModel transaction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoryProvider).categories;
    final state = ref.watch(transactionFormProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chỉnh sửa giao dịch'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: TransactionForm(
          categories: categories,
          isSaving: state.isSaving,
          initialType: transaction.type,
          initialCategoryId: transaction.categoryId,
          initialAmount: transaction.amount,
          initialTitle: transaction.title,
          initialNote: transaction.note,
          initialTransactionDate:
          DateTimeHelper.tryParse(transaction.transactionDate) ?? DateTime.now(),
          submitText: 'Lưu thay đổi',
          onSubmit: ({
            required String type,
            required int? categoryId,
            required double amount,
            required String title,
            String? note,
            required DateTime transactionDate,
          }) async {
            final updated =
            await ref.read(transactionFormProvider.notifier).update(
              transaction.id,
              UpdateTransactionRequest(
                categoryId: categoryId,
                type: type,
                amount: amount,
                title: title,
                note: note,
                transactionDate:
                DateTimeHelper.toBackendDateTime(transactionDate),
                inputMethod: 'manual',
              ),
            );

            if (!context.mounted) return;

            final formState = ref.read(transactionFormProvider);

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  updated != null
                      ? (formState.successMessage ?? 'Cập nhật thành công')
                      : (formState.errorMessage ?? 'Cập nhật thất bại'),
                ),
              ),
            );

            if (updated != null) {
              Navigator.pop(context, true);
            }
          },
        ),
      ),
    );
  }
}