import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../data/models/report_cash_flow_item_model.dart';

class CashFlowLineChart extends StatelessWidget {
  const CashFlowLineChart({
    super.key,
    required this.currentItems,
    required this.previousItems,
  });

  final List<ReportCashFlowItemModel> currentItems;
  final List<ReportCashFlowItemModel> previousItems;

  List<FlSpot> _toSpots(List<ReportCashFlowItemModel> items) {
    return List.generate(
      items.length,
          (index) => FlSpot(index.toDouble(), items[index].balance),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (currentItems.isEmpty && previousItems.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text('Chưa có dữ liệu cash flow'),
        ),
      );
    }

    final currentSpots = _toSpots(currentItems);
    final previousSpots = _toSpots(previousItems);

    return SizedBox(
      height: 280,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: true),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= currentItems.length) {
                    return const SizedBox.shrink();
                  }
                  final date = currentItems[index].date;
                  final label = date.length >= 10 ? date.substring(8, 10) : date;
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(label, style: const TextStyle(fontSize: 11)),
                  );
                },
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: currentSpots,
              isCurved: true,
              barWidth: 3,
              dotData: const FlDotData(show: false),
            ),
            LineChartBarData(
              spots: previousSpots,
              isCurved: true,
              barWidth: 3,
              dashArray: const [6, 4],
              dotData: const FlDotData(show: false),
            ),
          ],
        ),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
      ),
    );
  }
}