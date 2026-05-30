import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/date_time_helper.dart';
import '../../data/models/transaction_filter.dart';
import '../../data/models/transaction_model.dart';
import '../../data/repositories/transaction_repository.dart';

final transactionListProvider =
StateNotifierProvider<TransactionListNotifier, TransactionListState>((ref) {
  final repository = ref.watch(transactionRepositoryProvider);
  return TransactionListNotifier(repository);
});

class TransactionGroup {
  final String label;
  final List<TransactionModel> items;

  const TransactionGroup({
    required this.label,
    required this.items,
  });
}

class TransactionListState {
  final List<TransactionModel> transactions;
  final TransactionFilter filter;
  final bool isLoading;
  final String? errorMessage;
  final String searchKeyword;

  const TransactionListState({
    required this.transactions,
    required this.filter,
    required this.isLoading,
    this.errorMessage,
    required this.searchKeyword,
  });

  factory TransactionListState.initial() {
    return TransactionListState(
      transactions: const [],
      filter: TransactionFilter.initial(),
      isLoading: false,
      errorMessage: null,
      searchKeyword: '',
    );
  }

  TransactionListState copyWith({
    List<TransactionModel>? transactions,
    TransactionFilter? filter,
    bool? isLoading,
    String? errorMessage,
    String? searchKeyword,
  }) {
    return TransactionListState(
      transactions: transactions ?? this.transactions,
      filter: filter ?? this.filter,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      searchKeyword: searchKeyword ?? this.searchKeyword,
    );
  }
}

class TransactionListNotifier extends StateNotifier<TransactionListState> {
  TransactionListNotifier(this._repository)
      : super(TransactionListState.initial());

  final TransactionRepository _repository;

  Future<void> fetchTransactions() async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);

      final items = await _repository.getAll(state.filter);

      state = state.copyWith(
        isLoading: false,
        transactions: items,
      );
    } on DioException catch (e) {
      final err = e.error;
      state = state.copyWith(
        isLoading: false,
        errorMessage:
        err is ApiException ? err.message : 'Không tải được giao dịch',
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Không tải được giao dịch',
      );
    }
  }

  void updateFilter(TransactionFilter filter) {
    state = state.copyWith(filter: filter);
  }

  Future<void> applyAndFetch(TransactionFilter filter) async {
    state = state.copyWith(filter: filter);
    await fetchTransactions();
  }

  Future<void> clearFilters() async {
    state = state.copyWith(filter: TransactionFilter.initial());
    await fetchTransactions();
  }

  void updateSearchKeyword(String value) {
    state = state.copyWith(searchKeyword: value);
  }

  List<TransactionModel> get visibleTransactions {
    final keyword = state.searchKeyword.trim().toLowerCase();

    if (keyword.isEmpty) return state.transactions;

    return state.transactions.where((item) {
      final title = item.title.toLowerCase();
      final note = (item.note ?? '').toLowerCase();
      return title.contains(keyword) || note.contains(keyword);
    }).toList();
  }

  double get totalIncome {
    return visibleTransactions
        .where((item) => item.type == 'income')
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  double get totalExpense {
    return visibleTransactions
        .where((item) => item.type == 'expense')
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  List<TransactionGroup> get groupedTransactions {
    final Map<String, List<TransactionModel>> grouped = {
      'today': [],
      'yesterday': [],
      'thisWeek': [],
      'older': [],
    };

    for (final item in visibleTransactions) {
      final dt = DateTimeHelper.tryParse(item.transactionDate);
      final label = DateTimeHelper.transactionGroupLabel(dt);
      grouped[label]?.add(item);
    }

    final result = <TransactionGroup>[];

    for (final entry in grouped.entries) {
      if (entry.value.isNotEmpty) {
        result.add(
          TransactionGroup(
            label: entry.key,
            items: entry.value,
          ),
        );
      }
    }

    return result;
  }

  Future<void> removeLocal(int id) async {
    final updated =
    state.transactions.where((element) => element.id != id).toList();
    state = state.copyWith(transactions: updated);
  }
}