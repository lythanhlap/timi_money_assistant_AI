import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../transactions/data/models/transaction_model.dart';
import '../../../transactions/presentation/providers/transaction_list_provider.dart';

class CategoryTransactionState {
  final DateTime selectedMonth;
  final String searchQuery;

  CategoryTransactionState({
    required this.selectedMonth,
    this.searchQuery = '',
  });

  CategoryTransactionState copyWith({DateTime? selectedMonth, String? searchQuery}) {
    return CategoryTransactionState(
      selectedMonth: selectedMonth ?? this.selectedMonth,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

// Provider quản lý filter UI
final categoryFilterProvider = StateProvider.autoDispose<CategoryTransactionState>((ref) {
  return CategoryTransactionState(selectedMonth: DateTime.now());
});

final filteredCategoryTransactionsProvider = Provider.family<List<TransactionModel>, int>((ref, categoryId) {
  final allTransactions = ref.watch(transactionListProvider).transactions;
  final filter = ref.watch(categoryFilterProvider);

  return allTransactions.where((t) {
    final tDate = DateTime.parse(t.transactionDate);

    final isCategory = t.categoryId == categoryId;
    final isSameMonth = tDate.month == filter.selectedMonth.month &&
        tDate.year == filter.selectedMonth.year;

    final matchesSearch = t.title.toLowerCase().contains(filter.searchQuery.toLowerCase()) ||
        (t.note?.toLowerCase() ?? '').contains(filter.searchQuery.toLowerCase());

    return isCategory && isSameMonth && matchesSearch;
  }).toList();
});