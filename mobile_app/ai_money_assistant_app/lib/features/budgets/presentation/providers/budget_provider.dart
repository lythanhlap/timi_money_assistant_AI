import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/date_time_helper.dart';
import '../../data/models/budget_model.dart';
import '../../data/models/budget_progress_model.dart';
import '../../data/repositories/budget_repository.dart';

final budgetProvider =
StateNotifierProvider<BudgetNotifier, BudgetState>((ref) {
  final repository = ref.watch(budgetRepositoryProvider);
  return BudgetNotifier(repository);
});

class BudgetListItemViewModel {
  final BudgetModel budget;
  final BudgetProgressModel? progress;

  const BudgetListItemViewModel({
    required this.budget,
    this.progress,
  });
}

class BudgetMonthGroup {
  final String label;
  final int year;
  final int month;
  final List<BudgetListItemViewModel> items;

  const BudgetMonthGroup({
    required this.label,
    required this.year,
    required this.month,
    required this.items,
  });
}

class BudgetState {
  final List<BudgetModel> budgets;
  final List<BudgetProgressModel> warnings;
  final Map<int, BudgetProgressModel> progressMap;
  final bool isLoading;
  final String? errorMessage;
  final String statusFilter; // all, active, expired, alert, warning, exceeded
  final int? selectedYear;
  final int? selectedMonth;

  const BudgetState({
    required this.budgets,
    required this.warnings,
    required this.progressMap,
    required this.isLoading,
    this.errorMessage,
    required this.statusFilter,
    this.selectedYear,
    this.selectedMonth,
  });

  factory BudgetState.initial() {
    return const BudgetState(
      budgets: [],
      warnings: [],
      progressMap: {},
      isLoading: false,
      errorMessage: null,
      statusFilter: 'all',
      selectedYear: null,
      selectedMonth: null,
    );
  }

  BudgetState copyWith({
    List<BudgetModel>? budgets,
    List<BudgetProgressModel>? warnings,
    Map<int, BudgetProgressModel>? progressMap,
    bool? isLoading,
    String? errorMessage,
    String? statusFilter,
    int? selectedYear,
    int? selectedMonth,
    bool clearYear = false,
    bool clearMonth = false,
  }) {
    return BudgetState(
      budgets: budgets ?? this.budgets,
      warnings: warnings ?? this.warnings,
      progressMap: progressMap ?? this.progressMap,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      statusFilter: statusFilter ?? this.statusFilter,
      selectedYear: clearYear ? null : (selectedYear ?? this.selectedYear),
      selectedMonth: clearMonth ? null : (selectedMonth ?? this.selectedMonth),
    );
  }
}

class BudgetNotifier extends StateNotifier<BudgetState> {
  BudgetNotifier(this._repository) : super(BudgetState.initial());

  final BudgetRepository _repository;

  Future<void> fetchBudgets() async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);

      final budgets = await _repository.getAll();

      final progressResults = await Future.wait(
        budgets.map((b) async {
          try {
            return await _repository.getProgress(b.id);
          } catch (_) {
            return null;
          }
        }),
      );

      final Map<int, BudgetProgressModel> progressMap = {};
      for (final item in progressResults) {
        if (item != null) {
          progressMap[item.id] = item;
        }
      }

      state = state.copyWith(
        isLoading: false,
        budgets: budgets,
        progressMap: progressMap,
      );
    } on DioException catch (e) {
      final err = e.error;
      state = state.copyWith(
        isLoading: false,
        errorMessage:
        err is ApiException ? err.message : 'Không tải được ngân sách',
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Không tải được ngân sách',
      );
    }
  }

  Future<void> fetchWarnings() async {
    try {
      final warnings = await _repository.getWarnings();
      state = state.copyWith(warnings: warnings);
    } catch (_) {}
  }

  Future<void> refreshAll() async {
    await fetchBudgets();
    await fetchWarnings();
  }

  void setStatusFilter(String value) {
    state = state.copyWith(statusFilter: value);
  }

  void setYearFilter(int? year) {
    state = state.copyWith(
      selectedYear: year,
      clearYear: year == null,
      clearMonth: year == null,
    );
  }

  void setMonthFilter(int? month) {
    state = state.copyWith(
      selectedMonth: month,
      clearMonth: month == null,
    );
  }

  void clearFilters() {
    state = state.copyWith(
      statusFilter: 'all',
      clearYear: true,
      clearMonth: true,
    );
  }

  bool _isActive(BudgetModel budget) {
    final start = DateTimeHelper.tryParse(budget.startDate);
    final end = DateTimeHelper.tryParse(budget.endDate);
    if (start == null || end == null) return false;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final startOnly = DateTime(start.year, start.month, start.day);
    final endOnly = DateTime(end.year, end.month, end.day);

    return !today.isBefore(startOnly) && !today.isAfter(endOnly);
  }

  bool _isExpired(BudgetModel budget) {
    final end = DateTimeHelper.tryParse(budget.endDate);
    if (end == null) return false;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final endOnly = DateTime(end.year, end.month, end.day);

    return today.isAfter(endOnly);
  }

  int _statusRank(BudgetProgressModel? progress) {
    switch (progress?.status) {
      case 'exceeded':
        return 0;
      case 'warning':
        return 1;
      default:
        return 2;
    }
  }

  String _monthLabel(int year, int month) {
    final now = DateTime.now();

    if (year == now.year && month == now.month) {
      return 'Tháng này';
    }

    if (year == now.year) {
      return 'Tháng $month';
    }

    return 'Tháng $month/$year';
  }

  List<int> get availableYears {
    final years = state.budgets
        .map((e) => DateTimeHelper.tryParse(e.startDate)?.year)
        .whereType<int>()
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));

    if (years.isEmpty) {
      return [DateTime.now().year];
    }

    return years;
  }

  List<BudgetMonthGroup> get groupedBudgetItems {
    Iterable<BudgetModel> filtered = state.budgets;

    switch (state.statusFilter) {
      case 'active':
        filtered = filtered.where(_isActive);
        break;
      case 'expired':
        filtered = filtered.where(_isExpired);
        break;
      case 'alert':
        filtered = filtered.where((budget) {
          final progress = state.progressMap[budget.id];
          return progress?.status == 'warning' ||
              progress?.status == 'exceeded';
        });
        break;
      case 'warning':
        filtered = filtered.where((budget) {
          final progress = state.progressMap[budget.id];
          return progress?.status == 'warning';
        });
        break;
      case 'exceeded':
        filtered = filtered.where((budget) {
          final progress = state.progressMap[budget.id];
          return progress?.status == 'exceeded';
        });
        break;
      case 'all':
      default:
        break;
    }

    if (state.selectedYear != null) {
      filtered = filtered.where((budget) {
        final date = DateTimeHelper.tryParse(budget.startDate);
        return date?.year == state.selectedYear;
      });
    }

    if (state.selectedMonth != null) {
      filtered = filtered.where((budget) {
        final date = DateTimeHelper.tryParse(budget.startDate);
        return date?.month == state.selectedMonth;
      });
    }

    final Map<String, List<BudgetListItemViewModel>> grouped = {};

    for (final budget in filtered) {
      final date = DateTimeHelper.tryParse(budget.startDate);
      if (date == null) continue;

      final key = '${date.year}-${date.month}';

      grouped.putIfAbsent(key, () => []);
      grouped[key]!.add(
        BudgetListItemViewModel(
          budget: budget,
          progress: state.progressMap[budget.id],
        ),
      );
    }

    final entries = grouped.entries.toList()
      ..sort((a, b) {
        final aParts = a.key.split('-');
        final bParts = b.key.split('-');

        final aYear = int.parse(aParts[0]);
        final aMonth = int.parse(aParts[1]);

        final bYear = int.parse(bParts[0]);
        final bMonth = int.parse(bParts[1]);

        final aValue = aYear * 100 + aMonth;
        final bValue = bYear * 100 + bMonth;

        return bValue.compareTo(aValue);
      });

    final shouldLimitToRecentThreeMonths =
        state.selectedYear == null && state.selectedMonth == null;

    final limitedEntries =
    shouldLimitToRecentThreeMonths ? entries.take(3).toList() : entries;

    return limitedEntries.map((entry) {
      final parts = entry.key.split('-');
      final year = int.parse(parts[0]);
      final month = int.parse(parts[1]);

      final items = [...entry.value]
        ..sort((a, b) {
          final statusCompare =
          _statusRank(a.progress).compareTo(_statusRank(b.progress));
          if (statusCompare != 0) return statusCompare;

          final aDate = DateTimeHelper.tryParse(a.budget.startDate);
          final bDate = DateTimeHelper.tryParse(b.budget.startDate);

          if (aDate == null || bDate == null) return 0;
          return bDate.compareTo(aDate);
        });

      return BudgetMonthGroup(
        label: _monthLabel(year, month),
        year: year,
        month: month,
        items: items,
      );
    }).toList();
  }
}