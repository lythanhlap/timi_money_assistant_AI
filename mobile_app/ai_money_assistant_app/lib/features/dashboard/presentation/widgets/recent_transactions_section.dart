import 'package:ai_money_assistant_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../transactions/data/models/transaction_model.dart';
import '../../../transactions/presentation/widgets/transaction_list_item.dart';

class RecentTransactionsSection extends StatelessWidget {
  const RecentTransactionsSection({
    super.key,
    required this.items,
  });

  final List<TransactionModel> items;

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
              // 'Giao dịch gần đây',
              l10n.recentTransactions,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(l10n.noTransactions),
              )
            else
              ...items.map(
                    (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: TransactionListItem(
                    transaction: item,
                    onTap: () => context.push(
                      '/transactions/detail',
                      extra: item,
                    ),
                    onEdit: () => context.push(
                      '/transactions/edit',
                      extra: item,
                    ),
                    onDelete: () {},
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}