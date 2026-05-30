import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/date_time_helper.dart';
import '../../data/models/create_transaction_request.dart';
import '../../../categories/presentation/providers/category_provider.dart';
import '../providers/transaction_form_provider.dart';
import '../widgets/transaction_form.dart';

class CreateTransactionScreen extends ConsumerWidget {
  const CreateTransactionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoryProvider).categories;
    final state = ref.watch(transactionFormProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tạo giao dịch'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: TransactionForm(
          categories: categories,
          isSaving: state.isSaving,
          submitText: 'Tạo giao dịch',
          onSubmit: ({
            required String type,
            required int? categoryId,
            required double amount,
            required String title,
            String? note,
            required DateTime transactionDate,
          }) async {
            final created =
            await ref.read(transactionFormProvider.notifier).create(
              CreateTransactionRequest(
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
                  created != null
                      ? (formState.successMessage ?? 'Tạo thành công')
                      : (formState.errorMessage ?? 'Tạo thất bại'),
                ),
              ),
            );

            if (created != null) {
              Navigator.pop(context, true);
            }
          },
        ),
      ),
    );
  }
}