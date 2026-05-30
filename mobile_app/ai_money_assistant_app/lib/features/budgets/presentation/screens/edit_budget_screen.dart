import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/date_time_helper.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../categories/presentation/providers/category_provider.dart';
import '../../data/models/budget_model.dart';
import '../../data/models/update_budget_request.dart';
import '../providers/budget_form_provider.dart';
import '../widgets/budget_form.dart';

class EditBudgetScreen extends ConsumerWidget {
  const EditBudgetScreen({
    super.key,
    required this.budget,
  });

  final BudgetModel budget;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoryProvider).categories;
    final state = ref.watch(budgetFormProvider);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.editBudget)), // Chỉnh sửa ngân sách
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: BudgetForm(
          categories: categories,
          isSaving: state.isSaving,
          initialCategoryId: budget.categoryId,
          initialAmountLimit: budget.amountLimit,
          initialStartDate:
          DateTimeHelper.tryParse(budget.startDate) ?? DateTime.now(),
          initialEndDate:
          DateTimeHelper.tryParse(budget.endDate) ?? DateTime.now(),
          submitText: l10n.saveChanges,  // Lưu thay đổi
          onSubmit: ({
            required int categoryId,
            required double amountLimit,
            required DateTime startDate,
            required DateTime endDate,
          }) async {
            final updated = await ref.read(budgetFormProvider.notifier).update(
              budget.id,
              UpdateBudgetRequest(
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
                  updated != null
                      ? (formState.successMessage ?? l10n.updateSuccess)  // Cập nhật thành công
                      : (formState.errorMessage ?? l10n.updateFailed), // Cập nhật thất bại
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