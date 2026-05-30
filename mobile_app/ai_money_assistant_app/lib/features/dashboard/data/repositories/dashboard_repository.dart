import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../datasources/dashboard_remote_datasource.dart';
import '../models/dashboard_category_breakdown_item_model.dart';
import '../models/dashboard_model.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  final remote = ref.watch(dashboardRemoteDataSourceProvider);
  return DashboardRepository(remote);
});

class DashboardRepository {
  DashboardRepository(this._remote);

  final DashboardRemoteDataSource _remote;

  Future<DashboardModel> getDashboard({
    required int year,
    required int month,
  }) {
    return _remote.getDashboard(year: year, month: month);
  }

  Future<List<DashboardCategoryBreakdownItemModel>> getCategoryBreakdown({
    required String fromDate,
    required String toDate,
    required String type,
  }) {
    return _remote.getCategoryBreakdown(
      fromDate: fromDate,
      toDate: toDate,
      type: type,
    );
  }
}