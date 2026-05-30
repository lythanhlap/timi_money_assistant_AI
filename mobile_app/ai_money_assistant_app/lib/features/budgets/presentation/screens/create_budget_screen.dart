import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/date_time_helper.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../categories/presentation/providers/category_provider.dart';
import '../../data/models/create_budget_request.dart';
import '../providers/budget_form_provider.dart';
import '../widgets/budget_form.dart';

class CreateBudgetScreen extends ConsumerWidget {
  const CreateBudgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoryProvider).categories;
    final state = ref.watch(budgetFormProvider);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.createBudget)), // Tạo ngân sách
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: BudgetForm(
          categories: categories,
          isSaving: state.isSaving,
          submitText: l10n.createBudget, // Tạo ngân sách
          onSubmit: ({
            required int categoryId,
            required double amountLimit,
            required DateTime startDate,
            required DateTime endDate,
          }) async {
            final created = await ref.read(budgetFormProvider.notifier).create(
              CreateBudgetRequest(
                categoryId: categoryId,
                amountLimit: amountLimit,
                startDate: DateTimeHelper.toBackendDateTime(startDate)
                    .split(' ')
                    .first,
                endDate:
                DateTimeHelper.toBackendDateTime(endDate).split(' ').first,
              ),
            );

            if (!context.mounted) return;
            final formState = ref.read(budgetFormProvider);

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  created != null
                      ? (formState.successMessage ?? l10n.createSuccess) // Tạo thành công
                      : (formState.errorMessage ?? l10n.createFailed), // Tạo thất bại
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