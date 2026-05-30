import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../categories/presentation/providers/category_provider.dart';
import '../../data/models/budget_model.dart';
import '../providers/budget_form_provider.dart';
import '../providers/budget_provider.dart';
import '../widgets/budget_card.dart';

class BudgetsScreen extends ConsumerStatefulWidget {
  const BudgetsScreen({super.key});

  @override
  ConsumerState<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends ConsumerState<BudgetsScreen> {
  bool _isFilterVisible = false; // Mặc định là thu gọn (false)
  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await ref.read(budgetProvider.notifier).refreshAll();
      await ref.read(categoryProvider.notifier).fetchCategories();
    });
  }

  Future<void> _openEdit(BudgetModel budget) async {
    final result = await context.push(
      '/budgets/edit',
      extra: budget,
    );
    if (result == true) {
      await ref.read(budgetProvider.notifier).refreshAll();
    }
  }

  Future<void> _confirmDelete(BudgetModel budget) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteBudget), // Xóa ngân sách
        content: Text(
          // 'Bạn có chắc muốn xóa ngân sách "${budget.categoryName}" không?',
          l10n.confirmDeleteBudget(budget.categoryName), // Xóa ngân sách
        ),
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

    final success =
    await ref.read(budgetFormProvider.notifier).delete(budget.id);

    if (!mounted) return;

    final formState = ref.read(budgetFormProvider);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? (formState.successMessage ?? l10n.deleteSuccess)  // Xóa thành công
              : (formState.errorMessage ?? l10n.deleteFailed), // Xóa thất bại
        ),
      ),
    );

    if (success) {
      await ref.read(budgetProvider.notifier).refreshAll();
    }
  }

  Future<void> _handleLongPress(BudgetModel budget) async {
    await HapticFeedback.lightImpact();
    final l10n = AppLocalizations.of(context)!;
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: Text(l10n.edit), // Chỉnh sửa
                onTap: () {
                  Navigator.pop(context);
                  _openEdit(budget);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: Text(l10n.delete), // Xóa
                onTap: () {
                  Navigator.pop(context);
                  _confirmDelete(budget);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterChip({
    required String value,
    required String label,
    required String selectedValue,
    required VoidCallback onTap,
  }) {
    final selected = value == selectedValue;

    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(budgetProvider);
    final notifier = ref.read(budgetProvider.notifier);
    final groups = notifier.groupedBudgetItems;
    final years = notifier.availableYears;
    final l10n = AppLocalizations.of(context)!;

    // Kiểm tra xem có bộ lọc nào đang hoạt động hay không (khác mặc định)
    final bool isFilterActive = state.statusFilter != 'all' ||
        state.selectedYear != null ||
        state.selectedMonth != null;

    // lay canh bao theo thang nay
    final now = DateTime.now();
    final currentMonthWarnings = state.warnings.where((item) {
      final start = DateTime.tryParse(item.startDate);
      final end = DateTime.tryParse(item.endDate);

      if (start == null || end == null) return false;

      final monthStart = DateTime(now.year, now.month, 1);
      final monthEnd = DateTime(now.year, now.month + 1, 0);

      return !end.isBefore(monthStart) && !start.isAfter(monthEnd);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.budgets), // Ngân sách
        actions: [
          // Nút bấm đóng/mở bộ lọc kèm Badge thông báo
          IconButton(
            onPressed: () => setState(() => _isFilterVisible = !_isFilterVisible),
            icon: Badge(
              isLabelVisible: isFilterActive, // Hiện dấu chấm đỏ nếu đang có lọc
              child: Icon(_isFilterVisible ? Icons.filter_list_off : Icons.filter_list),
            ),
            tooltip: l10n.filter, // Bộ lọc
          ),
        ],
      ),
      body: Column(
        children: [
          // PHẦN BỘ LỌC CÓ THỂ THU GỌN
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: _isFilterVisible
                ? Column(
              children: [
                // 1. Chip lọc trạng thái
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip(
                          value: 'all',
                          label: l10n.all, // Tất cả
                          selectedValue: state.statusFilter,
                          onTap: () => notifier.setStatusFilter('all'),
                        ),
                        const SizedBox(width: 8),
                        _buildFilterChip(
                          value: 'active',
                          label: l10n.active,  // Active
                          selectedValue: state.statusFilter,
                          onTap: () => notifier.setStatusFilter('active'),
                        ),
                        const SizedBox(width: 8),
                        _buildFilterChip(
                          value: 'expired',
                          label: l10n.expired, // Expired
                          selectedValue: state.statusFilter,
                          onTap: () => notifier.setStatusFilter('expired'),
                        ),
                        const SizedBox(width: 8),
                        _buildFilterChip(
                          value: 'warning',
                          label: l10n.warning, // Cảnh báo
                          selectedValue: state.statusFilter,
                          onTap: () => notifier.setStatusFilter('warning'),
                        ),
                        const SizedBox(width: 8),
                        _buildFilterChip(
                          value: 'exceeded',
                          label: l10n.exceeded, // Vượt mức
                          selectedValue: state.statusFilter,
                          onTap: () => notifier.setStatusFilter('exceeded'),
                        ),
                      ],
                    ),
                  ),
                ),

                // 2. Dropdown Năm và Tháng
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: Row(
                    children: [
                      Flexible(
                        flex: 2,
                        child: DropdownButtonFormField<int?>(
                          isExpanded: true,
                          value: state.selectedYear,
                          decoration: InputDecoration(
                            labelText: l10n.year, // Năm
                            contentPadding: EdgeInsets.symmetric(horizontal: 10),
                          ),
                          items: [
                            DropdownMenuItem<int?>(value: null, child: Text(l10n.all)), // Tất cả
                            ...years.map((year) => DropdownMenuItem<int?>(value: year, child: Text('$year'))),
                          ],
                          onChanged: (value) => notifier.setYearFilter(value),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        flex: 3,
                        child: DropdownButtonFormField<int?>(
                          isExpanded: true,
                          value: state.selectedMonth,
                          decoration: InputDecoration(
                            labelText: l10n.month, // Tháng
                            contentPadding: EdgeInsets.symmetric(horizontal: 10),
                          ),
                          items: [
                            DropdownMenuItem<int?>(
                              value: null,
                              child: Text(l10n.lastThreeMonths, overflow: TextOverflow.ellipsis), // 3 tháng gần nhất
                            ),
                            ...List.generate(12, (index) => DropdownMenuItem<int?>(
                              value: index + 1,
                              // child: Text('Tháng ${index + 1}'),
                              child: Text(l10n.monthLabel(index + 1)),
                            )),
                          ],
                          onChanged: (value) => notifier.setMonthFilter(value),
                        ),
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        onPressed: () => notifier.clearFilters(),
                        icon: const Icon(Icons.filter_alt_off_outlined),
                        tooltip: l10n.clearFilter, // Xóa lọc
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
              ],
            )
                : const SizedBox.shrink(),
          ),

          // PHẦN NỘI DUNG CHÍNH (Warnings & List)
          Expanded(
            child: Column(
              children: [
                if (state.warnings.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      // onTap: () => notifier.setStatusFilter(
                      //   state.statusFilter == 'alert' ? 'all' : 'alert',
                      // ),
                      onTap: () {
                        final now = DateTime.now();

                        if (state.statusFilter == 'alert') {
                          notifier.clearFilters();
                        } else {
                          notifier.setStatusFilter('alert');
                          notifier.setYearFilter(now.year);
                          notifier.setMonthFilter(now.month);
                        }
                      },
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: BorderSide(
                            color: state.statusFilter == 'alert' ? Colors.amber : Colors.transparent,
                            width: 1.5,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              const Icon(Icons.warning_amber_rounded),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  state.statusFilter == 'alert'
                                      ? l10n.filteringAlertBudgets   // Đang lọc ngân sách cảnh báo / vượt mức
                                      : l10n.budgetAlertInThisMonth(currentMonthWarnings.length),
                                      // : 'Có ${currentMonthWarnings.length} ngân sách đang trong tình trạng cảnh báo hoặc vượt mức trong tháng này',
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                // state.statusFilter == 'alert' ? 'Bỏ lọc' : 'Xem',
                                state.statusFilter == 'alert'
                                    ? l10n.removeFilter
                                    : l10n.view,
                                style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                Expanded(
                  child: state.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : groups.isEmpty
                      ? Center(child: Text(l10n.noMatchingBudget)) // Không có ngân sách phù hợp
                      : RefreshIndicator(
                    onRefresh: () => ref.read(budgetProvider.notifier).refreshAll(),
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                      itemCount: groups.length,
                      itemBuilder: (context, groupIndex) {
                        final group = groups[groupIndex];
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(4, 12, 4, 10),
                              child: Text(
                                group.label,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            ...group.items.map(
                                  (item) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: BudgetCard(
                                  budget: item.budget,
                                  progress: item.progress,
                                  onTap: () async {
                                    final result = await context.push('/budgets/detail', extra: item.budget);
                                    if (result == true) await ref.read(budgetProvider.notifier).refreshAll();
                                  },
                                  onLongPress: () => _handleLongPress(item.budget),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'budgets_add_fab',
        onPressed: () async {
          final result = await context.push('/budgets/create');
          if (result == true) await ref.read(budgetProvider.notifier).refreshAll();
        },
        icon: const Icon(Icons.add),
        label: Text(l10n.add), // Thêm
      ),
    );
  }
}