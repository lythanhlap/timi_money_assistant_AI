import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/utils/currency_helper.dart';
import '../../data/models/report_daily_item_model.dart';
import '../../data/models/report_monthly_item_model.dart';
import '../../data/models/report_overview_model.dart';
import '../../data/models/report_weekly_item_model.dart';

class OverviewReportTab extends StatelessWidget {
  const OverviewReportTab({
    super.key,
    required this.data,
    required this.chartMode,
    required this.chartType,
    required this.dailyItems,
    required this.weeklyItems,
    required this.monthlyItems,
  });

  final ReportOverviewModel? data;
  final String chartMode;
  final String chartType;
  final List<ReportDailyItemModel> dailyItems;
  final List<ReportWeeklyItemModel> weeklyItems;
  final List<ReportMonthlyItemModel> monthlyItems;

  @override
  Widget build(BuildContext context) {
    if (data == null) {
      return const SizedBox.shrink();
    }

    final chartItems = _buildChartItems();
    final maxY = chartItems.isEmpty
        ? 10.0
        : (chartItems.map((e) => e.value).reduce((a, b) => a > b ? a : b) *
        1.2);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _SummaryBox(
                    label: 'Thu',
                    value: CurrencyHelper.formatVnd(data!.totalIncome),
                    icon: Icons.south_west_rounded,
                    color: Colors.green.shade600,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SummaryBox(
                    label: 'Chi',
                    value: CurrencyHelper.formatVnd(data!.totalExpense),
                    icon: Icons.north_east_rounded,
                    color: Colors.red.shade600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _SummaryBox(
              label: 'Số dư',
              value: CurrencyHelper.formatVnd(data!.balance),
              icon: Icons.account_balance_wallet_outlined,
              fullWidth: true,
              color: Colors.blue.shade600,
            ),
            const SizedBox(height: 20),
            if (chartItems.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Text('Chưa có dữ liệu biểu đồ'),
              )
            else
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: SizedBox(
                  key: ValueKey('$chartMode-$chartType'),
                  height: 280,
                  child: BarChart(
                    BarChartData(
                      maxY: maxY,
                      gridData: const FlGridData(show: true),
                      borderData: FlBorderData(show: false),
                      alignment: BarChartAlignment.spaceAround,
                      barTouchData: BarTouchData(
                        enabled: true,
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            final item = chartItems[group.x.toInt()];
                            return BarTooltipItem(
                              '${item.label}\n${CurrencyHelper.formatVnd(item.value)}',
                              const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            );
                          },
                        ),
                      ),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 52,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                _compactMoney(value),
                                style: const TextStyle(fontSize: 10),
                              );
                            },
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final index = value.toInt();
                              if (index < 0 || index >= chartItems.length) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  chartItems[index].label,
                                  style: const TextStyle(fontSize: 11),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      barGroups: List.generate(chartItems.length, (index) {
                        final item = chartItems[index];
                        return BarChartGroupData(
                          x: index,
                          barRods: [
                            BarChartRodData(
                              toY: item.value,
                              width: 18,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ],
                        );
                      }),
                    ),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOutCubic,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<_BarItem> _buildChartItems() {
    switch (chartMode) {
      case 'weekly':
        return weeklyItems
            .where((e) => e.type == chartType)
            .map(
              (e) => _BarItem(
            label: 'W${e.week}',
            value: e.totalAmount,
          ),
        )
            .toList();
      case 'monthly':
        return monthlyItems
            .where((e) => e.type == chartType)
            .map(
              (e) => _BarItem(
            label: 'T${e.month}',
            value: e.totalAmount,
          ),
        )
            .toList();
      case 'daily':
      default:
        return dailyItems
            .where((e) => e.type == chartType)
            .take(10)
            .map(
              (e) => _BarItem(
                label: _formatDayMonth(e.date),
            value: e.totalAmount,
          ),
        )
            .toList();
    }
  }

  static String _compactMoney(double value) {
    if (value >= 1000000000) {
      return '${(value / 1000000000).toStringAsFixed(1)}B';
    }
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    }
    if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(0)}K';
    }
    return value.toStringAsFixed(0);
  }

  static String _formatDayMonth(String raw) {
    final date = DateTime.tryParse(raw);
    if (date == null) return raw;
    return '${date.day}/${date.month}';
  }
}

class _BarItem {
  final String label;
  final double value;

  const _BarItem({
    required this.label,
    required this.value,
  });
}

class _SummaryBox extends StatelessWidget {
  const _SummaryBox({
    required this.label,
    required this.value,
    required this.icon,
    this.color,
    this.fullWidth = false,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color? color;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    // Neus ko truyền màu sẽ lấy màu mặc định của theme
    final iconColor = color ?? Theme.of(context).colorScheme.onSurfaceVariant;
    return Container(
      width: fullWidth ? double.infinity : null,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        // làm màu nền nhạt đi dựa trên màu icon
        color: color?.withValues(alpha: 0.1) ?? Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(18),
        border: color != null ? Border.all(color: color!.withValues(alpha: 0.2)) : null,
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label),
                const SizedBox(height: 4),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: iconColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}