import 'dart:math';

import 'package:flutter/material.dart';
import '../../../../core/utils/currency_helper.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/dashboard_summary_model.dart';

class DashboardSummaryCard extends StatelessWidget {
  const DashboardSummaryCard({
    super.key,
    required this.summary,
  });

  final DashboardSummaryModel summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final incomeColor = isDark ? Colors.greenAccent.shade400 : Colors.green.shade800;
    final expenseColor = isDark ? Colors.deepOrange.shade400 : Colors.deepOrange.shade700;

    final balanceColor = summary.balance >= 0
        ? (isDark ? Colors.blueAccent.shade200 : Colors.blue.shade400)
        : (isDark ? Colors.redAccent.shade200 : Colors.red.shade400);

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.only(left: 8, top: 10, bottom: 10, right: 8),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _MiniItem(
                    // label: 'Thu',
                    label: l10n.incomeShort,
                    value: CurrencyHelper.formatVnd(summary.totalIncome),
                    color: incomeColor,
                    icon: Icons.south_west,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MiniItem(
                    // label: 'Chi',
                    label: l10n.expenseShort,
                    value: CurrencyHelper.formatVnd(summary.totalExpense),
                    color: expenseColor,
                    icon: Icons.north_east,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _BalanceItem(
              value: CurrencyHelper.formatVnd(summary.balance),
              color: balanceColor,
              isPositive: summary.balance >= 0,
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniItem extends StatelessWidget {
  const _MiniItem({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BalanceItem extends StatelessWidget {
  const _BalanceItem({
    required this.value,
    required this.color,
    required this.isPositive,
  });

  final String value;
  final Color color;
  final bool isPositive;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color,
            color.withValues(alpha: 0.85),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            isPositive ? Icons.account_balance_wallet : Icons.warning_rounded,
            color: Colors.white,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  // isPositive ? 'Số dư hiện tại' : 'Số dư âm'
                  isPositive? l10n.currentBalance : l10n.negativeBalance,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}