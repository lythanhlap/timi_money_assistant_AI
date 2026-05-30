import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/models/report_by_category_item_model.dart';
import '../../data/models/report_cash_flow_item_model.dart';
import '../../data/models/report_daily_item_model.dart';
import '../../data/models/report_monthly_item_model.dart';
import '../../data/models/report_overview_model.dart';
import '../../data/models/report_query.dart';
import '../../data/models/report_weekly_item_model.dart';
import '../../data/repositories/report_repository.dart';

final reportProvider =
StateNotifierProvider<ReportNotifier, ReportState>((ref) {
  final repository = ref.watch(reportRepositoryProvider);
  return ReportNotifier(repository);
});

class ReportState {
  final bool isLoading;
  final String? errorMessage;
  final ReportQuery query;

  final String overviewChartMode; // daily / weekly / monthly
  final String overviewChartType; // income / expense
  final String cashFlowCompareType; // income / expense

  final ReportOverviewModel? overview;
  final List<ReportDailyItemModel> dailyItems;
  final List<ReportWeeklyItemModel> weeklyItems;
  final List<ReportMonthlyItemModel> monthlyItems;
  final List<ReportByCategoryItemModel> byCategoryItems;
  final List<ReportCashFlowItemModel> cashFlowItems;
  final List<ReportCashFlowItemModel> previousCashFlowItems;

  const ReportState({
    required this.isLoading,
    this.errorMessage,
    required this.query,
    required this.overviewChartMode,
    required this.overviewChartType,
    required this.cashFlowCompareType,
    this.overview,
    required this.dailyItems,
    required this.weeklyItems,
    required this.monthlyItems,
    required this.byCategoryItems,
    required this.cashFlowItems,
    required this.previousCashFlowItems,
  });

  factory ReportState.initial() {
    return ReportState(
      isLoading: false,
      errorMessage: null,
      query: ReportQuery.initial(),
      overviewChartMode: 'daily',
      overviewChartType: 'expense',
      cashFlowCompareType: 'expense',
      overview: null,
      dailyItems: const [],
      weeklyItems: const [],
      monthlyItems: const [],
      byCategoryItems: const [],
      cashFlowItems: const [],
      previousCashFlowItems: const [],
    );
  }

  ReportState copyWith({
    bool? isLoading,
    String? errorMessage,
    ReportQuery? query,
    String? overviewChartMode,
    String? overviewChartType,
    String? cashFlowCompareType,
    ReportOverviewModel? overview,
    List<ReportDailyItemModel>? dailyItems,
    List<ReportWeeklyItemModel>? weeklyItems,
    List<ReportMonthlyItemModel>? monthlyItems,
    List<ReportByCategoryItemModel>? byCategoryItems,
    List<ReportCashFlowItemModel>? cashFlowItems,
    List<ReportCashFlowItemModel>? previousCashFlowItems,
    bool clearOverview = false,
  }) {
    return ReportState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      query: query ?? this.query,
      overviewChartMode: overviewChartMode ?? this.overviewChartMode,
      overviewChartType: overviewChartType ?? this.overviewChartType,
      cashFlowCompareType: cashFlowCompareType ?? this.cashFlowCompareType,
      overview: clearOverview ? null : (overview ?? this.overview),
      dailyItems: dailyItems ?? this.dailyItems,
      weeklyItems: weeklyItems ?? this.weeklyItems,
      monthlyItems: monthlyItems ?? this.monthlyItems,
      byCategoryItems: byCategoryItems ?? this.byCategoryItems,
      cashFlowItems: cashFlowItems ?? this.cashFlowItems,
      previousCashFlowItems:
      previousCashFlowItems ?? this.previousCashFlowItems,
    );
  }
}

class ReportNotifier extends StateNotifier<ReportState> {
  ReportNotifier(this._repository) : super(ReportState.initial());

  final ReportRepository _repository;

  void setQuery(ReportQuery query) {
    state = state.copyWith(query: query);
  }

  void setOverviewChartMode(String mode) {
    state = state.copyWith(overviewChartMode: mode);
  }

  void setOverviewChartType(String type) {
    state = state.copyWith(overviewChartType: type);
  }

  void setCashFlowCompareType(String type) {
    state = state.copyWith(cashFlowCompareType: type);
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  String _date(DateTime d) {
    return '${d.year}-${_two(d.month)}-${_two(d.day)}';
  }

  ({String fromDate, String toDate}) _monthRange(DateTime baseDate) {
    final firstDay = DateTime(baseDate.year, baseDate.month, 1);
    final lastDay = DateTime(baseDate.year, baseDate.month + 1, 0);

    return (
    fromDate: _date(firstDay),
    toDate: _date(lastDay),
    );
  }

  ({String fromDate, String toDate}) _previousMonthRange() {
    final now = DateTime.now();
    final previousMonthDate = DateTime(now.year, now.month - 1, 1);
    return _monthRange(previousMonthDate);
  }

  Future<void> applyPreset(String preset) async {
    final now = DateTime.now();

    DateTime from;
    DateTime to;
    int year = now.year;

    switch (preset) {
      case 'this_week':
        final start = now.subtract(Duration(days: now.weekday - 1));
        from = DateTime(start.year, start.month, start.day);
        to = DateTime(now.year, now.month, now.day);
        break;
      case 'this_month':
        from = DateTime(now.year, now.month, 1);
        to = DateTime(now.year, now.month + 1, 0);
        break;
      case 'last_month':
        from = DateTime(now.year, now.month - 1, 1);
        to = DateTime(now.year, now.month, 0);
        year = from.year;
        break;
      case 'last_3_months':
        from = DateTime(now.year, now.month - 2, 1);
        to = DateTime(now.year, now.month + 1, 0);
        break;
      case 'this_year':
        from = DateTime(now.year, 1, 1);
        to = DateTime(now.year, 12, 31);
        break;
      default:
        return;
    }

    state = state.copyWith(
      query: state.query.copyWith(
        preset: preset,
        fromDate: _date(from),
        toDate: _date(to),
        year: year,
      ),
    );

    await loadReports();
  }

  Future<void> loadReports() async {
    final query = state.query;

    if (query.fromDate == null || query.toDate == null || query.year == null) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Thiếu thông tin thời gian để tải báo cáo',
      );
      return;
    }

    try {
      state = state.copyWith(
        isLoading: true,
        errorMessage: null,
      );

      final previousRange = _previousMonthRange();

      final results = await Future.wait([
        _repository.getOverview(
          fromDate: query.fromDate!,
          toDate: query.toDate!,
        ),
        _repository.getDaily(
          fromDate: query.fromDate!,
          toDate: query.toDate!,
        ),
        _repository.getWeekly(
          fromDate: query.fromDate!,
          toDate: query.toDate!,
        ),
        _repository.getMonthly(
          year: query.year!,
        ),
        _repository.getByCategory(
          fromDate: query.fromDate!,
          toDate: query.toDate!,
          type: query.type,
        ),
        _repository.getCashFlow(
          fromDate: query.fromDate!,
          toDate: query.toDate!,
        ),
        _repository.getCashFlow(
          fromDate: previousRange.fromDate,
          toDate: previousRange.toDate,
        ),
      ]);

      state = state.copyWith(
        isLoading: false,
        errorMessage: null,
        overview: results[0] as ReportOverviewModel,
        dailyItems: results[1] as List<ReportDailyItemModel>,
        weeklyItems: results[2] as List<ReportWeeklyItemModel>,
        monthlyItems: results[3] as List<ReportMonthlyItemModel>,
        byCategoryItems: results[4] as List<ReportByCategoryItemModel>,
        cashFlowItems: results[5] as List<ReportCashFlowItemModel>,
        previousCashFlowItems: results[6] as List<ReportCashFlowItemModel>,
      );
    } on DioException catch (e) {
      final err = e.error;
      state = state.copyWith(
        isLoading: false,
        errorMessage:
        err is ApiException ? err.message : 'Không tải được báo cáo',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Không tải được báo cáo: $e',
      );
    }
  }
}