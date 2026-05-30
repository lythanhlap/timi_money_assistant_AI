import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/utils/currency_helper.dart';
import '../../../../core/utils/icon_color_helper.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../budgets/data/models/budget_overview_model.dart';

class BudgetLimitOverviewSection extends StatelessWidget {
  const BudgetLimitOverviewSection({
    super.key,
    required this.overview,
  });

  final BudgetOverviewModel overview;

  @override
  Widget build(BuildContext context) {
    final items = overview.items;
    final l10n = AppLocalizations.of(context)!;

    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    final topItems = [...items]
      ..sort(
            (a, b) => b.usedPercentage.compareTo(a.usedPercentage),
      );

    final previewItems = topItems.take(8).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    // 'Tổng quan hạn mức',
                    l10n.budgetOverview,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                _StatusBadge(status: overview.status),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${overview.fromDate} → ${overview.toDate}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _TotalLimitBox(
                    totalLimit: overview.totalLimit,
                    totalSpent: overview.totalSpent,
                    remainingAmount: overview.remainingAmount,
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 112,
                  height: 112,
                  child: _BudgetCategoryDonut(
                    items: items,
                    totalSpent: overview.totalSpent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: previewItems.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final item = previewItems[index];

                  final color = item.categoryColor != null
                      ? IconColorHelper.hexToColor(item.categoryColor)
                      : Colors.indigo;

                  return _CategoryPercentChip(
                    label: item.categoryName,
                    percent: item.usedPercentage,
                    color: color,
                  );
                },
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 112,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: topItems.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  return SizedBox(
                    width: 230,
                    child: _BudgetMiniCard(item: topItems[index]),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            const Divider(),
            _InfoRow(
              label: l10n.spentInPeriod, // 'Đã dùng trong kỳ',
              value: CurrencyHelper.formatVnd(overview.totalSpent),
              // trendText: overview.status == 'safe' ? 'Ổn định' : 'Cần chú ý',
              trendText: overview.status == 'safe' ? l10n.safe : l10n.warning,
              isPositive: overview.status == 'safe',
            ),
            const SizedBox(height: 14),
            _InfoRow(
              label: l10n.remainingInPeriod, // 'Còn lại trong kỳ',
              value: CurrencyHelper.formatVnd(
                // overview.remainingAmount < 0 ? 0 : overview.remainingAmount,
                overview.remainingAmount,
              ),
              trendText:
              // overview.status == 'exceeded' ? 'Vượt hạn mức' : 'Khả dụng',
              overview.status == 'exceeded' ? l10n.overLimit : l10n.available,
              isPositive: overview.status != 'exceeded',
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.status,
  });

  final String status;

  @override
  Widget build(BuildContext context) {
    Color color;
    String text;
    final l10n = AppLocalizations.of(context)!;
    switch (status) {
      case 'exceeded':
        color = Colors.red;
        text = l10n.overLimit; // 'Vượt hạn mức'
        break;
      case 'warning':
        color = Colors.orange;
        text = l10n.warning; // 'Cảnh báo'
        break;
      default:
        color = Colors.green;
        text = l10n.safe; // 'An toàn'
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w800,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _TotalLimitBox extends StatelessWidget {
  const _TotalLimitBox({
    required this.totalLimit,
    required this.totalSpent,
    required this.remainingAmount,
  });

  final double totalLimit;
  final double totalSpent;
  final double remainingAmount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Text('Tổng quan hạn mức', style: Theme.of(context).textTheme.labelMedium),
          Text(l10n.budgetOverview, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 6),
          Text(
            // 'Hạn mức kỳ này',
            l10n.periodLimit, // 'Hạn mức kỳ này'
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Text(
            CurrencyHelper.formatVnd(totalLimit),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            // 'Đã dùng: ${CurrencyHelper.formatVnd(totalSpent)}',
            l10n.usedAmount(CurrencyHelper.formatVnd(totalSpent)), // 'Đã dùng: ${CurrencyHelper.formatVnd(totalSpent)}'
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 4),
          Text(
            // 'Còn lại: ${CurrencyHelper.formatVnd(remainingAmount < 0 ? 0 : remainingAmount)}',
            l10n.remainingAmountLabel(CurrencyHelper.formatVnd(remainingAmount < 0 ? 0 : remainingAmount)), // 'Còn lại: ${CurrencyHelper.formatVnd(remainingAmount < 0 ? 0 : remainingAmount)}'
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _BudgetCategoryDonut extends StatelessWidget {
  const _BudgetCategoryDonut({
    required this.items,
    required this.totalSpent,
  });

  final List<BudgetOverviewItemModel> items;
  final double totalSpent;

  @override
  Widget build(BuildContext context) {
    final chartItems = items.where((item) => item.spentAmount > 0).toList();
    final l10n = AppLocalizations.of(context)!;

    if (chartItems.isEmpty || totalSpent <= 0) {
      return Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: 0,
            strokeWidth: 10,
            backgroundColor:
            Theme.of(context).colorScheme.surfaceContainerHighest,
          ),
          Text(
            '0%',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      );
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        PieChart(
          PieChartData(
            centerSpaceRadius: 34,
            sectionsSpace: 2,
            sections: chartItems.map((item) {
              final color = item.categoryColor != null
                  ? IconColorHelper.hexToColor(item.categoryColor)
                  : Colors.indigo;

              return PieChartSectionData(
                value: item.spentAmount,
                color: color,
                radius: 20,
                title: '',
              );
            }).toList(),
          ),
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutCubic,
        ),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              // 'Đã dùng',
              l10n.usedAmountText, // 'Đã dùng'
              style: Theme.of(context).textTheme.labelSmall,
            ),
            Text(
              CurrencyHelper.formatVnd(totalSpent),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CategoryPercentChip extends StatelessWidget {
  const _CategoryPercentChip({
    required this.label,
    required this.percent,
    required this.color,
  });

  final String label;
  final double percent;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '${percent.toStringAsFixed(0)}% $label',
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _BudgetMiniCard extends StatelessWidget {
  const _BudgetMiniCard({
    required this.item,
  });

  final BudgetOverviewItemModel item;

  @override
  Widget build(BuildContext context) {
    final color = item.categoryColor != null
        ? IconColorHelper.hexToColor(item.categoryColor)
        : Colors.indigo;

    final icon = IconColorHelper.stringToIconData(item.categoryIcon);
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: item.status == 'exceeded'
              ? Colors.red
              : item.status == 'warning'
              ? Colors.orange
              : Colors.transparent,
          width: item.status == 'safe' ? 0 : 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 60,
            height: 60,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 52,
                  height: 52,
                  child: CircularProgressIndicator(
                    value: (item.usedPercentage / 100).clamp(0.0, 1.0),
                    strokeWidth: 6,
                    color: item.status == 'exceeded'
                        ? Colors.red
                        : item.status == 'warning'
                        ? Colors.orange
                        : color,
                    backgroundColor:
                    Theme.of(context).colorScheme.surface,
                  ),
                ),
                Icon(icon, size: 20, color: color),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.categoryName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  // 'Đã dùng: ${CurrencyHelper.formatVnd(item.spentAmount)}',
                  l10n.spentAmount(CurrencyHelper.formatVnd(item.spentAmount)), // 'Đã dùng: ${CurrencyHelper.formatVnd(item.spentAmount)}'
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: l10n.limitLabel, // 'Hạn mức: ',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.8),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextSpan(
                        text: CurrencyHelper.formatVnd(item.amountLimit),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    required this.trendText,
    required this.isPositive,
  });

  final String label;
  final String value;
  final String trendText;
  final bool isPositive;

  @override
  Widget build(BuildContext context) {
    final color = isPositive ? Colors.green : Colors.red;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
        Icon(
          isPositive ? Icons.arrow_drop_up : Icons.arrow_drop_down,
          color: color,
        ),
        Text(
          trendText,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}