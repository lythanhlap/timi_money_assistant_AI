import 'package:flutter/material.dart';

import '../../../../core/utils/currency_helper.dart';
import '../../../../core/utils/date_time_helper.dart';
import '../../../../core/utils/icon_color_helper.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/budget_model.dart';
import '../../data/models/budget_progress_model.dart';
import 'budget_progress_bar.dart';

class BudgetCard extends StatelessWidget {
  const BudgetCard({
    super.key,
    required this.budget,
    required this.progress,
    required this.onTap,
    required this.onLongPress,
  });

  final BudgetModel budget;
  final BudgetProgressModel? progress;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final color = budget.categoryColor != null
        ? IconColorHelper.hexToColor(budget.categoryColor)
        : Colors.deepOrange;
    final icon = IconColorHelper.stringToIconData(budget.categoryIcon);

    Color borderColor = Colors.transparent;
    if (progress?.status == 'warning') {
      borderColor = Colors.amber;
    } else if (progress?.status == 'exceeded') {
      borderColor = Colors.red;
    }

    final dateText = _formatBudgetDateRange(
      budget.startDate,
      budget.endDate,
    );

    final l10n = AppLocalizations.of(context)!;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: borderColor,
          width: borderColor == Colors.transparent ? 0.8 : 1.8,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: color.withValues(alpha: 0.15),
                    child: Icon(icon, color: color),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          budget.categoryName,
                          style:
                          Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          dateText,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    CurrencyHelper.formatVnd(budget.amountLimit),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              if (progress != null) ...[
                const SizedBox(height: 14),
                BudgetProgressBar(
                  usedPercentage: progress!.usedPercentage,
                  status: progress!.status,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        // 'Đã dùng: ${CurrencyHelper.formatVnd(progress!.spentAmount)}',
                        l10n.spentAmount(CurrencyHelper.formatVnd(progress!.spentAmount)),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      progress!.status == 'exceeded'
                          ? l10n.exceeded // Vượt mức
                          : progress!.status == 'warning'
                          ? l10n.warning // Cảnh báo
                          : l10n.safe, // An toàn
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: progress!.status == 'exceeded'
                            ? Colors.red
                            : progress!.status == 'warning'
                            ? Colors.amber.shade800
                            : Colors.green,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatBudgetDateRange(String start, String end) {
    final startDate = DateTimeHelper.tryParse(start);
    final endDate = DateTimeHelper.tryParse(end);

    if (startDate == null || endDate == null) {
      return '$start → $end';
    }

    return '${DateTimeHelper.formatDateOnly(startDate)} → ${DateTimeHelper.formatDateOnly(endDate)}';
  }
}