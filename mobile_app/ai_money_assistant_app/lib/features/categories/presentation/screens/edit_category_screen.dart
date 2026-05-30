import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/models/category_model.dart';
import '../providers/category_provider.dart';
import '../widgets/category_form.dart';

class EditCategoryScreen extends ConsumerWidget {
  const EditCategoryScreen({
    super.key,
    required this.category,
  });

  final CategoryModel category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(categoryProvider);

    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.editCategory), // Chỉnh sửa danh mục
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: CategoryForm(
          isSaving: state.isSaving,
          initialName: category.name,
          initialType: category.type,
          initialIcon: category.icon,
          initialColor: category.color,
          submitText: l10n.saveChanges, // Lưu thay đổi
          onSubmit: ({
            required String name,
            required String type,
            String? icon,
            String? color,
          }) async {
            final ok = await ref.read(categoryProvider.notifier).updateCategory(
              id: category.id,
              name: name,
              type: type,
              icon: icon,
              color: color,
            );

            if (!context.mounted) return;
            final newState = ref.read(categoryProvider);

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  ok
                      ? (newState.successMessage ?? l10n.updateSuccess) // Cập nhật thành công
                      : (newState.errorMessage ?? l10n.updateFailed), // Cập nhật thất bại
                ),
              ),
            );

            if (ok) {
              Navigator.pop(context);
            }
          },
        ),
      ),
    );
  }
}