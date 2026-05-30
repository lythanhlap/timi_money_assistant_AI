import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../transactions/data/models/transaction_filter.dart';
import '../../../transactions/data/models/transaction_model.dart';
import '../../../transactions/data/repositories/transaction_repository.dart';
import '../../data/models/budget_model.dart';

final budgetTransactionsProvider =
FutureProvider.family<List<TransactionModel>, BudgetModel>((ref, budget) async {
  final repository = ref.watch(transactionRepositoryProvider);

  return repository.getAll(
    TransactionFilter(
      categoryId: budget.categoryId,
      fromDate: budget.startDate,
      toDate: budget.endDate,
    ),
  );
});