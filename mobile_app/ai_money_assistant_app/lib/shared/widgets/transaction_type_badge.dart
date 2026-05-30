import 'package:flutter/material.dart';

class TransactionTypeBadge extends StatelessWidget {
  const TransactionTypeBadge({
    super.key,
    required this.type,
  });

  final String type;

  @override
  Widget build(BuildContext context) {
    final isIncome = type == 'income';

    final bgColor = isIncome
        ? Colors.green.withValues(alpha: 0.12)
        : Colors.deepOrange.withValues(alpha: 0.12);

    final textColor = isIncome ? Colors.green.shade700 : Colors.deepOrange;

    final icon = isIncome ? Icons.south_west : Icons.north_east;
    final label = isIncome ? 'Thu nhập' : 'Chi tiêu';

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: textColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}