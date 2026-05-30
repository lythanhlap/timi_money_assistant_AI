import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/currency_helper.dart';
import '../../../../core/utils/icon_color_helper.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/dashboard_budget_warning_model.dart';

class BudgetWarningsSection extends StatelessWidget {
  const BudgetWarningsSection({
    super.key,
    required this.items,
  });

  final List<DashboardBudgetWarningModel> items;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              // 'Cảnh báo ngân sách',
              l10n.budgetWarnings,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            if (items.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                // child: Text('Chưa có cảnh báo ngân sách'),
                child: Text(l10n.noBudgetWarnings),
              )
            else
              ...items.map((item) {
                final color = item.categoryColor != null
                    ? IconColorHelper.hexToColor(item.categoryColor)
                    : Colors.deepOrange;
                final icon = IconColorHelper.stringToIconData(item.categoryIcon);

                final progress = (item.usedPercentage / 100).clamp(0.0, 1.0);

                Color progressColor = item.status == 'exceeded'
                    ? Colors.red
                    : item.status == 'warning'
                    ? Colors.amber
                    : Colors.green;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      context.push('/budgets/detail', extra: item.id);
                    },
                    splashColor: color.withValues(alpha: 0.2),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: item.status == 'exceeded'
                              ? Colors.red
                              : Colors.amber,
                          width: 1.5,
                        ),
                      ),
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
                                child: Text(
                                  item.categoryName,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: item.status == 'exceeded'
                                      ? Colors.red.withValues(alpha: 0.42)
                                      : Colors.amber.withValues(alpha: 0.22),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  item.status == 'exceeded'
                                      ? l10n.budgetExceeded
                                      : l10n.budgetWarning,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          // thanh %
                          LinearProgressIndicator(
                            // value: (item.usedPercentage / 100).clamp(0, 1),
                            value: progress,
                            borderRadius: BorderRadius.circular(999),
                            color: progressColor,
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  // 'Đã dùng: ${CurrencyHelper.formatVnd(item.spentAmount)}',
                                  l10n.spentAmount(
                                    CurrencyHelper.formatVnd(
                                        item.spentAmount),
                                  ),
                                ),
                              ),
                              Text(
                                '${item.usedPercentage.toStringAsFixed(0)}%',
                                style: TextStyle(
                                  color: progressColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}