import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../datasources/report_remote_datasource.dart';
import '../models/report_by_category_item_model.dart';
import '../models/report_cash_flow_item_model.dart';
import '../models/report_daily_item_model.dart';
import '../models/report_monthly_item_model.dart';
import '../models/report_overview_model.dart';
import '../models/report_weekly_item_model.dart';

final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  final remote = ref.watch(reportRemoteDataSourceProvider);
  return ReportRepository(remote);
});

class ReportRepository {
  ReportRepository(this._remote);

  final ReportRemoteDataSource _remote;

  Future<ReportOverviewModel> getOverview({
    required String fromDate,
    required String toDate,
  }) =>
      _remote.getOverview(fromDate: fromDate, toDate: toDate);

  Future<List<ReportDailyItemModel>> getDaily({
    required String fromDate,
    required String toDate,
  }) =>
      _remote.getDaily(fromDate: fromDate, toDate: toDate);

  Future<List<ReportWeeklyItemModel>> getWeekly({
    required String fromDate,
    required String toDate,
  }) =>
      _remote.getWeekly(fromDate: fromDate, toDate: toDate);

  Future<List<ReportMonthlyItemModel>> getMonthly({
    required int year,
  }) =>
      _remote.getMonthly(year: year);

  Future<List<ReportByCategoryItemModel>> getByCategory({
    required String fromDate,
    required String toDate,
    required String type,
  }) =>
      _remote.getByCategory(
        fromDate: fromDate,
        toDate: toDate,
        type: type,
      );

  Future<List<ReportCashFlowItemModel>> getCashFlow({
    required String fromDate,
    required String toDate,
  }) =>
      _remote.getCashFlow(fromDate: fromDate, toDate: toDate);
}