import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../budgets/data/models/budget_overview_model.dart';
import '../../../budgets/data/repositories/budget_repository.dart';

class ReportBudgetOverviewParams {
  final String fromDate;
  final String toDate;

  const ReportBudgetOverviewParams({
    required this.fromDate,
    required this.toDate,
  });

  @override
  bool operator ==(Object other) {
    return other is ReportBudgetOverviewParams &&
        other.fromDate == fromDate &&
        other.toDate == toDate;
  }

  @override
  int get hashCode => Object.hash(fromDate, toDate);
}

final reportBudgetOverviewProvider =
FutureProvider.family<BudgetOverviewModel, ReportBudgetOverviewParams>(
      (ref, params) {
    final repository = ref.watch(budgetRepositoryProvider);

    return repository.getOverview(
      fromDate: params.fromDate,
      toDate: params.toDate,
    );
  },
);