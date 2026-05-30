import 'package:flutter/material.dart';

import '../../../../core/utils/currency_helper.dart';
import '../../data/models/report_weekly_item_model.dart';
import 'report_bar_chart.dart';

class WeeklyReportTab extends StatelessWidget {
  const WeeklyReportTab({
    super.key,
    required this.items,
  });

  final List<ReportWeeklyItemModel> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Center(child: Text('Chưa có dữ liệu weekly'));
    }

    final chartItems = items.map((item) {
      return ReportBarChartItem(
        label: 'W${item.week}',
        value: item.totalAmount,
      );
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ReportBarChart(items: chartItems),
          ),
        ),
        const SizedBox(height: 12),
        ...items.map((item) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              child: ListTile(
                title: Text('Tuần ${item.week} / ${item.year}'),
                subtitle: Text(item.type == 'income' ? 'Thu nhập' : 'Chi tiêu'),
                trailing: Text(CurrencyHelper.formatVnd(item.totalAmount)),
              ),
            ),
          );
        }),
      ],
    );
  }
}