import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/utils/currency_helper.dart';
import '../../data/models/report_cash_flow_item_model.dart';

class CashFlowReportTab extends StatelessWidget {
  const CashFlowReportTab({
    super.key,
    required this.items,
    required this.previousItems,
    required this.compareType,
  });

  final List<ReportCashFlowItemModel> items;
  final List<ReportCashFlowItemModel> previousItems;
  final String compareType; // income / expense

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty && previousItems.isEmpty) {
      return const SizedBox.shrink();
    }

    final currentSpots = _toSpots(items, compareType);
    final previousSpots = _toSpots(previousItems, compareType);

    final currentValues = items.map((e) => _pickValue(e, compareType)).toList();
    final previousValues =
    previousItems.map((e) => _pickValue(e, compareType)).toList();

    final maxCurrent = currentValues.isEmpty
        ? 0.0
        : currentValues.reduce((a, b) => a > b ? a : b);
    final maxPrevious = previousValues.isEmpty
        ? 0.0
        : previousValues.reduce((a, b) => a > b ? a : b);

    final maxY = ((maxCurrent > maxPrevious ? maxCurrent : maxPrevious) * 1.2)
        .clamp(10.0, double.infinity);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    compareType == 'expense'
                        ? 'Xu hướng giao dịch'
                        : 'Xu hướng giao dịch',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 300,
              child: LineChart(
                LineChartData(
                  minY: 0,
                  maxY: maxY,
                  gridData: const FlGridData(show: true),
                  borderData: FlBorderData(show: false),
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipItems: (spots) {
                        return spots.map((spot) {
                          final index = spot.x.toInt();
                          String label = index >= 0 && index < items.length
                              ? (items[index].date.length >= 10
                              ? items[index].date.substring(8, 10)
                              : items[index].date)
                              : '';
                          return LineTooltipItem(
                            '$label\n${CurrencyHelper.formatVnd(spot.y)}',
                            const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          );
                        }).toList();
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
                        interval: items.length > 8 ? 2 : 1,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < 0 || index >= items.length) {
                            return const SizedBox.shrink();
                          }
                          final date = items[index].date;
                          final label = _formatDayMonth(date);
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              label,
                              style: const TextStyle(fontSize: 11),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: currentSpots,
                      isCurved: true,
                      color: Colors.blue,
                      barWidth: 3,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.blue.withValues(alpha: 0.10),
                      ),
                    ),
                    LineChartBarData(
                      spots: previousSpots,
                      isCurved: true,
                      color: Colors.deepOrange,
                      barWidth: 3,
                      dotData: const FlDotData(show: false),
                      dashArray: const [6, 4],
                    ),
                  ],
                ),
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
              ),
            ),
            const SizedBox(height: 12),
            const Row(
              children: [
                _LegendLine(label: 'Tháng này', color: Colors.blue, dashed: false),
                SizedBox(width: 16),
                _LegendLine(
                  label: 'Tháng trước',
                  color: Colors.deepOrange,
                  dashed: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<FlSpot> _toSpots(List<ReportCashFlowItemModel> items, String type) {
    return List.generate(
      items.length,
          (index) => FlSpot(index.toDouble(), _pickValue(items[index], type)),
    );
  }

  double _pickValue(ReportCashFlowItemModel item, String type) {
    return type == 'income' ? item.totalIncome : item.totalExpense;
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

class _LegendLine extends StatelessWidget {
  const _LegendLine({
    required this.label,
    required this.color,
    required this.dashed,
  });

  final String label;
  final Color color;
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 22,
          height: 4,
          decoration: BoxDecoration(
            color: dashed ? color.withValues(alpha: 0.6) : color,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        const SizedBox(width: 6),
        Text(label),
      ],
    );
  }
}