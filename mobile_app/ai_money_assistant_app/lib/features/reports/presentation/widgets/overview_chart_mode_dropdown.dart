import 'package:flutter/material.dart';

class OverviewChartModeDropdown extends StatelessWidget {
  const OverviewChartModeDropdown({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: const InputDecoration(
        labelText: 'Kiểu biểu đồ tổng quan',
      ),
      items: const [
        DropdownMenuItem(
          value: 'daily',
          child: Text('Daily'),
        ),
        DropdownMenuItem(
          value: 'weekly',
          child: Text('Weekly'),
        ),
        DropdownMenuItem(
          value: 'monthly',
          child: Text('Monthly'),
        ),
      ],
      onChanged: (newValue) {
        if (newValue != null) onChanged(newValue);
      },
    );
  }
}