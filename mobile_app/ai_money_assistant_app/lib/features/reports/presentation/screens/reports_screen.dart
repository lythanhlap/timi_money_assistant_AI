import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/report_preset_helper.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../budgets/presentation/providers/budget_provider.dart';
import '../providers/report_budget_overview_provider.dart';
import '../providers/report_provider.dart';
import '../services/report_export_service.dart';
import '../widgets/by_category_report_tab.dart';
import '../widgets/cash_flow_report_tab.dart';
import '../widgets/export_report_dialog.dart';
import '../widgets/overview_chart_mode_dropdown.dart';
import '../widgets/overview_report_tab.dart';
import '../widgets/report_filter_bar.dart';
import '../widgets/budget_limit_overview_section.dart';
import '../../../../core/utils/widget_capture_helper.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  final _exportService = ReportExportService();
  final _overviewChartKey = GlobalKey();
  final _categoryChartKey = GlobalKey();
  final _cashFlowChartKey = GlobalKey();
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await ref.read(reportProvider.notifier).loadReports();
      // await ref.read(budgetProvider.notifier).refreshAll();;
    });
  }

  Future<void> _pickFromDate() async {
    final query = ref.read(reportProvider).query;
    final l10n = AppLocalizations.of(context)!;

    final currentFrom = DateTime.tryParse(query.fromDate ?? '');
    final currentTo = DateTime.tryParse(query.toDate ?? '');

    final picked = await showDatePicker(
      context: context,
      initialDate: currentFrom ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: currentTo ?? DateTime(2100),
    );

    if (picked == null) return;

    if (currentTo != null && picked.isAfter(currentTo)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.startDateAfterEndDate), // 'Ngày bắt đầu không được lớn hơn ngày kết thúc'
        ),
      );
      return;
    }

    String two(int n) => n.toString().padLeft(2, '0');
    final value = '${picked.year}-${two(picked.month)}-${two(picked.day)}';

    ref.read(reportProvider.notifier).setQuery(
      query.copyWith(
        fromDate: value,
        preset: 'custom',
      ),
    );

    await ref.read(reportProvider.notifier).loadReports();
  }

  Future<void> _pickToDate() async {
    final l10n = AppLocalizations.of(context)!;
    final query = ref.read(reportProvider).query;

    final currentFrom = DateTime.tryParse(query.fromDate ?? '');
    final currentTo = DateTime.tryParse(query.toDate ?? '');

    final picked = await showDatePicker(
      context: context,
      initialDate: currentTo ?? currentFrom ?? DateTime.now(),
      firstDate: currentFrom ?? DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked == null) return;

    if (currentFrom != null && picked.isBefore(currentFrom)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.endDateBeforeStartDate), // 'Ngày kết thúc không được nhỏ hơn ngày bắt đầu'
        ),
      );
      return;
    }

    String two(int n) => n.toString().padLeft(2, '0');
    final value = '${picked.year}-${two(picked.month)}-${two(picked.day)}';

    ref.read(reportProvider.notifier).setQuery(
      query.copyWith(
        toDate: value,
        preset: 'custom',
      ),
    );

    await ref.read(reportProvider.notifier).loadReports();
  }

  Future<void> _showExportDialog() async {
    final state = ref.read(reportProvider);

    await showDialog<void>(
      context: context,
      builder: (context) {
        return ExportReportDialog(
          currentFromDate: state.query.fromDate,
          currentToDate: state.query.toDate,
          onExportPdf: _exportPdf,
          onExportExcel: _exportExcel,
        );
      },
    );
  }

  Future<void> _exportPdf({
    required String preset,
    String? fromDate,
    String? toDate,
  }) async {
    if (_isExporting) return;

    setState(() => _isExporting = true);
    final l10n = AppLocalizations.of(context)!;

    try {
      final notifier = ref.read(reportProvider.notifier);
      final currentQuery = ref.read(reportProvider).query;

      if (preset == 'current' || preset == 'custom') {
        notifier.setQuery(
          currentQuery.copyWith(
            preset: preset,
            fromDate: fromDate,
            toDate: toDate,
            year: fromDate != null ? DateTime.tryParse(fromDate)?.year : currentQuery.year,
          ),
        );

        await notifier.loadReports();
      } else {
        await notifier.applyPreset(preset);
      }

      await Future.delayed(const Duration(milliseconds: 800));

      final state = ref.read(reportProvider);

      final periodLabel = ReportPresetHelper.toLabel(
        preset: preset,
        fromDate: state.query.fromDate,
        toDate: state.query.toDate,
      );

      final overviewImage = await WidgetCaptureHelper.capturePng(
        _overviewChartKey,
      );

      final categoryImage = await WidgetCaptureHelper.capturePng(
        _categoryChartKey,
      );

      final cashFlowImage = await WidgetCaptureHelper.capturePng(
        _cashFlowChartKey,
      );


      print('OVERVIEW IMAGE: ${overviewImage?.length}');
      print('CATEGORY IMAGE: ${categoryImage?.length}');
      print('CASHFLOW IMAGE: ${cashFlowImage?.length}');

      await _exportService.exportPdf(
        title: l10n.financeReport, // 'Báo cáo tài chính'
        periodLabel: periodLabel,
        overview: state.overview,
        byCategoryItems: state.byCategoryItems,
        cashFlowItems: state.cashFlowItems,
        overviewChartImage: overviewImage,
        categoryChartImage: categoryImage,
        cashFlowChartImage: cashFlowImage,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.exportPdfSuccess)), // 'Xuất PDF thành công'
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.exportPdfFailed(e))), // 'Xuất PDF thất bại: $e'
      );
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }


  Future<void> _exportExcel({
    required String preset,
    String? fromDate,
    String? toDate,
  }) async {
    if (_isExporting) return;

    setState(() => _isExporting = true);
    final l10n = AppLocalizations.of(context)!;

    try {
      final notifier = ref.read(reportProvider.notifier);
      final currentQuery = ref.read(reportProvider).query;

      if (preset == 'current' || preset == 'custom') {
        notifier.setQuery(
          currentQuery.copyWith(
            preset: preset,
            fromDate: fromDate,
            toDate: toDate,
            year: fromDate != null ? DateTime.tryParse(fromDate)?.year : currentQuery.year,
          ),
        );

        await notifier.loadReports();
      } else {
        await notifier.applyPreset(preset);
      }

      final state = ref.read(reportProvider);

      final periodLabel = ReportPresetHelper.toLabel(
        preset: preset,
        fromDate: state.query.fromDate,
        toDate: state.query.toDate,
      );

      await _exportService.exportExcel(
        periodLabel: periodLabel,
        overview: state.overview,
        byCategoryItems: state.byCategoryItems,
        cashFlowItems: state.cashFlowItems,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.exportExcelSuccess)), // 'Đã xuất Excel thành công'
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.exportExcelFailed(e))), // 'Xuất Excel thất bại: $e'
      );
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(reportProvider);
    final fromDate = state.query.fromDate;
    final toDate = state.query.toDate;
    final l10n = AppLocalizations.of(context)!;

    final budgetOverviewAsync = fromDate != null && toDate != null
        ? ref.watch(
      reportBudgetOverviewProvider(
        ReportBudgetOverviewParams(
          fromDate: fromDate,
          toDate: toDate,
        ),
      ),
    ) : null;

    final budgetState = ref.watch(budgetProvider);
    final budgetItems = budgetState.budgets.map((budget) {
      return BudgetListItemViewModel(
        budget: budget,
        progress: budgetState.progressMap[budget.id],
      );
    }).toList();
    final budgetNotifier = ref.read(budgetProvider.notifier);

    final reportFrom = DateTime.tryParse(state.query.fromDate ?? '');
    final reportTo = DateTime.tryParse(state.query.toDate ?? '');

    // final budgetItemsForReport = budgetItems.where((item) {
    //   final start = DateTime.tryParse(item.budget.startDate);
    //   final end = DateTime.tryParse(item.budget.endDate);
    //
    //   if (reportFrom == null || reportTo == null || start == null || end == null) {
    //     return true;
    //   }
    //
    //   final overlaps = !end.isBefore(reportFrom) && !start.isAfter(reportTo);
    //   return overlaps;
    // }).toList();

    return Scaffold(
      body: SafeArea(
        child: state.isLoading
            ? const Center(child: CircularProgressIndicator())
            : state.errorMessage != null
            ? Center(child: Text(state.errorMessage!))
            : ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    // 'Reports',
                    l10n.reportsTitle,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                _isExporting
                    ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : IconButton(
                  onPressed: _showExportDialog,
                  icon: const Icon(Icons.download_outlined),
                  tooltip: l10n.exportReport, // 'Xuất báo cáo'
                ),
              ],
            ),
            ReportFilterBar(
              query: state.query,
              onPickFromDate: _pickFromDate,
              onPickToDate: _pickToDate,
            ),
            RepaintBoundary(
              key: _overviewChartKey,
              child: OverviewReportTab(
                data: state.overview,
                chartMode: state.overviewChartMode,
                chartType: state.overviewChartType,
                dailyItems: state.dailyItems,
                weeklyItems: state.weeklyItems,
                monthlyItems: state.monthlyItems,
              ),
            ),
            const SizedBox(height: 12),
            OverviewChartModeDropdown(
              value: state.overviewChartMode,
              onChanged: (value) {
                ref.read(reportProvider.notifier).setOverviewChartMode(value);
              },
            ),
            const SizedBox(height: 12),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(
                  value: 'expense',
                  label: Text(l10n.expense), // 'Chi tiêu'
                ),
                ButtonSegment(
                  value: 'income',
                  label: Text(l10n.income), // 'Thu nhập'
                ),
              ],
              selected: {state.overviewChartType},
              onSelectionChanged: (value) {
                ref
                    .read(reportProvider.notifier)
                    .setOverviewChartType(value.first);
              },
            ),
            const SizedBox(height: 16),
            RepaintBoundary(
              key: _categoryChartKey,
              child: ByCategoryReportTab(
                items: state.byCategoryItems,
                type: state.query.type,
                fromDate: state.query.fromDate!,
                toDate: state.query.toDate!,
                onTypeChanged: (type) async {
                  ref.read(reportProvider.notifier).setQuery(
                    state.query.copyWith(type: type),
                  );
                  await ref.read(reportProvider.notifier).loadReports();
                },
              ),
            ),
            const SizedBox(height: 16),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(
                  value: 'expense',
                  label: Text(l10n.expenseCompare), // 'So sánh Chi tiêu'
                ),
                ButtonSegment(
                  value: 'income',
                  label: Text(l10n.incomeCompare), // 'So sánh Thu nhập'
                ),
              ],
              selected: {state.cashFlowCompareType},
              onSelectionChanged: (value) {
                ref
                    .read(reportProvider.notifier)
                    .setCashFlowCompareType(value.first);
              },
            ),
            const SizedBox(height: 12),
            RepaintBoundary(
              key: _cashFlowChartKey,
              child: CashFlowReportTab(
                items: state.cashFlowItems,
                previousItems: state.previousCashFlowItems,
                compareType: state.cashFlowCompareType,
              ),
            ),
            const SizedBox(height: 16),
            if (budgetOverviewAsync != null)
              budgetOverviewAsync.when(
                data: (overview) => BudgetLimitOverviewSection(
                  overview: overview,
                ),
                loading: () => const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
                error: (error, _) => Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    // child: Text('Không tải được tổng quan hạn mức: $error'),
                    child: Text(l10n.cannotLoadBudgetLimitOverview( error)),
                  ),
                ),
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}