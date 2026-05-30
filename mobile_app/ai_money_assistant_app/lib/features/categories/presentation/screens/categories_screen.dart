import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../providers/category_provider.dart';
import '../widgets/category_list_item.dart';

import 'package:flutter/services.dart';

import 'category_detail_transactions_screen.dart';


class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(categoryProvider.notifier).fetchCategories();
    });
  }

  Future<void> _deleteCategory(int id) async {
    final l10n = AppLocalizations.of(context)!;

    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteCategory), // 'Xóa danh mục'
        content: Text(l10n.confirmDeleteCategory), // 'Bạn có chắc muốn xóa danh mục này không?'
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel), // Hủy
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete), // Xóa
          ),
        ],
      ),
    ) ??
        false;

    if (!ok) return;

    final success = await ref.read(categoryProvider.notifier).deleteCategory(id);
    if (!mounted) return;

    final state = ref.read(categoryProvider);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? (state.successMessage ?? l10n.deleteSuccess) // 'Xóa thành công'
              : (state.errorMessage ?? l10n.deleteFailed), // 'Xóa thất bại'
        ),
      ),
    );
  }

  void _showContextMenu(BuildContext context, dynamic item) {
    // rung thieets bi
    HapticFeedback.vibrate();
    final l10n = AppLocalizations.of(context)!;

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: Text(l10n.edit), // 'Chỉnh sửa'
              onTap: () {
                Navigator.pop(context);
                context.push('/categories/edit', extra: item);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: Text(l10n.deleteCategory, style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _deleteCategory(item.id);
              },
            ),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(categoryProvider);
    final notifier = ref.read(categoryProvider.notifier);
    final categories = notifier.filteredCategories;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.categoriesTitle), // 'Danh mục'
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/categories/create'),
        icon: const Icon(Icons.add),
        label: Text(l10n.add), // 'Thêm'
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: SegmentedButton<String>(
              segments: [
                ButtonSegment(
                  value: 'all',
                  label: Text(l10n.allCategories),
                ),
                ButtonSegment(
                  value: 'expense',
                  label: Text(l10n.expense),
                ),
                ButtonSegment(
                  value: 'income',
                  label: Text(l10n.income),
                ),
              ],
              selected: {state.selectedFilter},
              onSelectionChanged: (value) {
                notifier.setFilter(value.first);
              },
            ),
          ),
          Expanded(
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : categories.isEmpty
                ? Center(
              child: Text(l10n.noCategories), // 'Chưa có danh mục nào'
            )
                : RefreshIndicator(
              onRefresh: () => notifier.fetchCategories(),
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: categories.length,
                separatorBuilder: (_, __) =>
                const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final item = categories[index];
                  return GestureDetector(
                    onLongPress: () => _showContextMenu(context, item),
                    onTap: () {
                      // Điều hướng sang màn hình chi tiết giao dịch của danh mục
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CategoryDetailTransactionsScreen(category: item),
                        ),
                      );
                    },
                    child: CategoryListItem(
                      category: item,
                      onEdit: () => context.push(
                        '/categories/edit',
                        extra: item,
                      ),
                      onDelete: () => _deleteCategory(item.id),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}