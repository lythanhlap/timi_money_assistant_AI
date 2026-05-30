import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/currency_helper.dart';
import '../../../../core/utils/date_time_helper.dart';
import '../../../../core/utils/icon_color_helper.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../transactions/presentation/widgets/transaction_list_item.dart';
import '../../data/models/budget_model.dart';
import '../providers/budget_form_provider.dart';
import '../providers/budget_transactions_provider.dart';
import '../widgets/budget_progress_bar.dart';

class BudgetDetailScreen extends ConsumerStatefulWidget {
  const BudgetDetailScreen({
    super.key,
    this.budget,
    this.budgetId,
  });

  final BudgetModel? budget;
  final int? budgetId;

  @override
  ConsumerState<BudgetDetailScreen> createState() => _BudgetDetailScreenState();
}

class _BudgetDetailScreenState extends ConsumerState<BudgetDetailScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      // fix load A 1-2s util to B
      ref.read(budgetFormProvider.notifier).resetDetail();
      // ref.read(budgetFormProvider.notifier).fetchDetail(widget.budget.id);
      final id = widget.budget?.id ?? widget.budgetId;

      if (id != null) {
        ref.read(budgetFormProvider.notifier).fetchDetail(id);
      }
    });
  }

  Future<void> _deleteBudget() async {
    final budget = ref.read(budgetFormProvider).budget ?? widget.budget;
    final id = budget?.id ?? widget.budgetId;

    if (id == null) return;
    final l10n = AppLocalizations.of(context)!;

    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteBudget), // Xóa ngân sách
        content: Text(
          // 'Bạn có chắc muốn xóa ngân sách "${widget.budget?.categoryName}" không?',
          l10n.confirmDeleteBudget(widget.budget?.categoryName ?? l10n.unknownCategory ), // Xóa ngân sách
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel), // Hủy
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete), // xóa
          ),
        ],
      ),
    ) ??
        false;

    if (!ok) return;

    final success =
    await ref.read(budgetFormProvider.notifier).delete(id);

    if (!mounted) return;

    final state = ref.read(budgetFormProvider);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? (state.successMessage ?? l10n.deleteSuccess) // Xóa thành công
              : (state.errorMessage ?? l10n.deleteFailed), // Xóa thất bại
        ),
      ),
    );

    if (success) {
      context.pop(true);
    }
  }

  String _formatBudgetDateRange(String start, String end) {
    final startDate = DateTimeHelper.tryParse(start);
    final endDate = DateTimeHelper.tryParse(end);

    if (startDate == null || endDate == null) {
      return '$start → $end';
    }

    return '${DateTimeHelper.formatDateOnly(startDate)} → ${DateTimeHelper.formatDateOnly(endDate)}';
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(budgetFormProvider);
    final l10n = AppLocalizations.of(context)!;
    if (state.isDetailLoading && state.budget == null) {
      return const Scaffold(
        body: SafeArea(
          child: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }
    final budget = state.budget ?? widget.budget;
    if (budget == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final progress = state.progress;
    final transactionsAsync = ref.watch(budgetTransactionsProvider(budget));

    final color = budget.categoryColor != null
        ? IconColorHelper.hexToColor(budget.categoryColor)
        : Colors.deepOrange;
    final icon = IconColorHelper.stringToIconData(budget.categoryIcon);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.budgetDetail), // Chi tiết ngân sách),  // Chi tiết ngân sách
        actions: [
          IconButton(
            onPressed: () async {
              final result = await context.push(
                '/budgets/edit',
                extra: budget,
              );
              if (!context.mounted) return;
              if (result == true) {
                context.pop(true);
              }
            },
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            onPressed: _deleteBudget,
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
                    radius: 28,
                    backgroundColor: color.withValues(alpha: 0.15),
                    child: Icon(icon, color: color),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          budget.categoryName,
                          style:
                          Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          CurrencyHelper.formatVnd(budget.amountLimit),
                          style:
                          Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                        ),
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
                  title: Text(l10n.time),  // Thời gian
                  subtitle: Text(
                    _formatBudgetDateRange(
                      budget.startDate,
                      budget.endDate,
                    ),
                  ),
                ),
                if (progress != null) ...[
                  ListTile(
                    title: Text(l10n.spent),  // Đã chi
                    subtitle: Text(
                      CurrencyHelper.formatVnd(progress.spentAmount),
                    ),
                  ),
                  ListTile(
                    title: Text(l10n.remaining), // Còn lại
                    subtitle: Text(
                      CurrencyHelper.formatVnd(progress.remainingAmount),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: BudgetProgressBar(
                      usedPercentage: progress.usedPercentage,
                      status: progress.status,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    // 'Giao dịch thuộc ngân sách này',
                    l10n.budgetTransactions, // Giao dịch thuộc ngân sách này
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  transactionsAsync.when(
                    data: (transactions) {
                      if (transactions.isEmpty) {
                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          // child: Text('Chưa có giao dịch nào trong ngân sách này'),
                          child: Text(l10n.noBudgetTransactions), // Chưa có giao dịch nào trong ngân sách này
                        );
                      }

                      return Column(
                        children: transactions
                            .map(
                              (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: TransactionListItem(
                              transaction: item,
                              onTap: () => context.push(
                                '/transactions/detail',
                                extra: item,
                              ),
                              onEdit: () => context.push(
                                '/transactions/edit',
                                extra: item,
                              ),
                              onDelete: () {},
                            ),
                          ),
                        )
                            .toList(),
                      );
                    },
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
                    error: (_, __) =>  Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      // child: Text('Không tải được danh sách giao dịch'),
                      child: Text(l10n.cannotLoadTransactions),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}