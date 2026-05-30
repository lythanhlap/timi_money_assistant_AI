import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../datasources/budget_remote_datasource.dart';
import '../models/budget_model.dart';
import '../models/budget_overview_model.dart';
import '../models/budget_progress_model.dart';
import '../models/create_budget_request.dart';
import '../models/update_budget_request.dart';

final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  final remote = ref.watch(budgetRemoteDataSourceProvider);
  return BudgetRepository(remote);
});

class BudgetRepository {
  BudgetRepository(this._remote);

  final BudgetRemoteDataSource _remote;

  Future<List<BudgetModel>> getAll() => _remote.getAll();

  Future<BudgetModel> getById(int id) => _remote.getById(id);

  Future<BudgetModel> create(CreateBudgetRequest request) =>
      _remote.create(request);

  Future<BudgetModel> update(int id, UpdateBudgetRequest request) =>
      _remote.update(id, request);

  Future<void> delete(int id) => _remote.delete(id);

  Future<BudgetProgressModel> getProgress(int id) => _remote.getProgress(id);

  Future<List<BudgetProgressModel>> getWarnings() => _remote.getWarnings();

  Future<BudgetOverviewModel> getOverview({
    required String fromDate,
    required String toDate,
  }) {
    return _remote.getOverview(
      fromDate: fromDate,
      toDate: toDate,
    );
  }
}