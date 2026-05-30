// category_transaction_filter_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../transactions/data/models/transaction_model.dart';
import '../../../transactions/presentation/providers/transaction_list_provider.dart';

class CategoryFilterState {
  final DateTime? selectedDate; // Nếu có giá trị sẽ lọc theo ngày cụ thể
  final DateTime? selectedMonth; // Lọc theo tháng/năm
  final String searchQuery;

  CategoryFilterState({this.selectedDate, this.selectedMonth, this.searchQuery = ''});

  CategoryFilterState copyWith({DateTime? selectedDate, DateTime? selectedMonth, String? searchQuery, bool clearDate = false}) {
    return CategoryFilterState(
      selectedDate: clearDate ? null : (selectedDate ?? this.selectedDate),
      selectedMonth: clearDate ? null : (selectedMonth ?? this.selectedMonth),
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

final categoryFilterProvider = StateProvider.autoDispose<CategoryFilterState>((ref) =>
    CategoryFilterState(selectedMonth: DateTime.now())); // Mặc định tháng hiện tại

final filteredTransactionsByCategoryProvider = Provider.family<List<TransactionModel>, int>((ref, categoryId) {
  final allTransactions = ref.watch(transactionListProvider).transactions;
  final filter = ref.watch(categoryFilterProvider);

  return allTransactions.where((t) {
    final tDate = DateTime.parse(t.transactionDate);
    final matchesCategory = t.categoryId == categoryId;
    final matchesSearch = t.title.toLowerCase().contains(filter.searchQuery.toLowerCase());

    bool matchesTime = true;
    if (filter.selectedDate != null) {
      // Lọc chính xác ngày
      matchesTime = tDate.year == filter.selectedDate!.year &&
          tDate.month == filter.selectedDate!.month &&
          tDate.day == filter.selectedDate!.day;
    } else if (filter.selectedMonth != null) {
      // Lọc theo tháng
      matchesTime = tDate.year == filter.selectedMonth!.year &&
          tDate.month == filter.selectedMonth!.month;
    }

    return matchesCategory && matchesSearch && matchesTime;
  }).toList();
});