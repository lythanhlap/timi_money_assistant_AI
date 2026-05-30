import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/models/dashboard_category_breakdown_item_model.dart';
import '../../data/models/dashboard_model.dart';
import '../../data/repositories/dashboard_repository.dart';

final dashboardProvider =
StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  final repository = ref.watch(dashboardRepositoryProvider);
  return DashboardNotifier(repository);
});

class DashboardState {
  final DashboardModel? dashboard;
  final List<DashboardCategoryBreakdownItemModel> categoryBreakdown;
  final bool isLoading;
  final String? errorMessage;
  final int selectedYear;
  final int selectedMonth;
  final String selectedChartType;

  const DashboardState({
    this.dashboard,
    required this.categoryBreakdown,
    required this.isLoading,
    this.errorMessage,
    required this.selectedYear,
    required this.selectedMonth,
    required this.selectedChartType,
  });

  factory DashboardState.initial() {
    final now = DateTime.now();
    return DashboardState(
      dashboard: null,
      categoryBreakdown: const [],
      isLoading: false,
      errorMessage: null,
      selectedYear: now.year,
      selectedMonth: now.month,
      selectedChartType: 'expense',
    );
  }

  DashboardState copyWith({
    DashboardModel? dashboard,
    List<DashboardCategoryBreakdownItemModel>? categoryBreakdown,
    bool? isLoading,
    String? errorMessage,
    int? selectedYear,
    int? selectedMonth,
    String? selectedChartType,
  }) {
    return DashboardState(
      dashboard: dashboard ?? this.dashboard,
      categoryBreakdown: categoryBreakdown ?? this.categoryBreakdown,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      selectedYear: selectedYear ?? this.selectedYear,
      selectedMonth: selectedMonth ?? this.selectedMonth,
      selectedChartType: selectedChartType ?? this.selectedChartType,
    );
  }
}

class DashboardNotifier extends StateNotifier<DashboardState> {
  DashboardNotifier(this._repository) : super(DashboardState.initial());

  final DashboardRepository _repository;

  String _two(int value) => value.toString().padLeft(2, '0');

  ({String fromDate, String toDate}) _monthRange(int year, int month) {
    final firstDay = DateTime(year, month, 1);
    final lastDay = DateTime(year, month + 1, 0);

    return (
    fromDate: '${firstDay.year}-${_two(firstDay.month)}-${_two(firstDay.day)}',
    toDate: '${lastDay.year}-${_two(lastDay.month)}-${_two(lastDay.day)}',
    );
  }

  Future<void> fetchDashboard() async {
    try {
      state = state.copyWith(
        isLoading: true,
        errorMessage: null,
      );

      final range = _monthRange(state.selectedYear, state.selectedMonth);

      final results = await Future.wait([
        _repository.getDashboard(
          year: state.selectedYear,
          month: state.selectedMonth,
        ),
        _repository.getCategoryBreakdown(
          fromDate: range.fromDate,
          toDate: range.toDate,
          type: state.selectedChartType,
        ),
      ]);

      state = state.copyWith(
        isLoading: false,
        dashboard: results[0] as DashboardModel,
        categoryBreakdown:
        results[1] as List<DashboardCategoryBreakdownItemModel>,
      );
    } on DioException catch (e) {
      final err = e.error;
      state = state.copyWith(
        isLoading: false,
        errorMessage:
        err is ApiException ? err.message : 'Không tải được dashboard',
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Không tải được dashboard',
      );
    }
  }

  Future<void> updateMonthYear({
    required int year,
    required int month,
  }) async {
    state = state.copyWith(
      selectedYear: year,
      selectedMonth: month,
    );
    await fetchDashboard();
  }

  Future<void> updateChartType(String type) async {
    state = state.copyWith(
      selectedChartType: type,
    );
    await fetchDashboard();
  }
}