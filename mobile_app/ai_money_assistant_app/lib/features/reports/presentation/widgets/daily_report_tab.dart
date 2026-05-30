import 'package:flutter/material.dart';

import '../../../../core/utils/currency_helper.dart';
import '../../data/models/report_daily_item_model.dart';
import 'report_bar_chart.dart';

class DailyReportTab extends StatelessWidget {
  const DailyReportTab({
    super.key,
    required this.items,
  });

  final List<ReportDailyItemModel> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Center(child: Text('Chưa có dữ liệu daily'));
    }

    final chartItems = items.take(10).map((item) {
      final label = item.date.length >= 10 ? item.date.substring(8, 10) : item.date;
      return ReportBarChartItem(
        label: label,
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
                title: Text(item.date),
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