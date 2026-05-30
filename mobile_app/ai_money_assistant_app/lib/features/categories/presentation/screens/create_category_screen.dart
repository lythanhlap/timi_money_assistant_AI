import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../providers/category_provider.dart';
import '../widgets/category_form.dart';

class CreateCategoryScreen extends ConsumerWidget {
  const CreateCategoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(categoryProvider);

    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tạo danh mục'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: CategoryForm(
          isSaving: state.isSaving,
          submitText: l10n.createCategory, // Tạo danh mục
          onSubmit: ({
            required String name,
            required String type,
            String? icon,
            String? color,
          }) async {
            final ok = await ref.read(categoryProvider.notifier).createCategory(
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
                      ? (newState.successMessage ?? l10n.createSuccess) // Tạo thành công
                      : (newState.errorMessage ?? l10n.createFailed), // Tạo  thất bại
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