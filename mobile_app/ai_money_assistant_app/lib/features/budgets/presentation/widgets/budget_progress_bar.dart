import 'package:flutter/material.dart';

class BudgetProgressBar extends StatelessWidget {
  const BudgetProgressBar({
    super.key,
    required this.usedPercentage,
    required this.status,
  });

  final double usedPercentage;
  final String status;

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case 'exceeded':
        color = Colors.red;
        break;
      case 'warning':
        color = Colors.amber;
        break;
      default:
        color = Colors.green;
    }

    final progressValue = (usedPercentage / 100).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinearProgressIndicator(
          value: progressValue,
          color: color,
          backgroundColor:
          Theme.of(context).colorScheme.surfaceContainerHighest,
          minHeight: 10,
          borderRadius: BorderRadius.circular(999),
        ),
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            '${usedPercentage.toStringAsFixed(0)}%',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}