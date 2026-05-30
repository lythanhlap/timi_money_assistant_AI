import 'package:flutter/material.dart';

import '../../../../core/utils/currency_helper.dart';
import '../../../../core/utils/date_time_helper.dart';
import '../../../../core/utils/icon_color_helper.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/transaction_type_badge.dart';
import '../../data/models/transaction_model.dart';

class TransactionListItem extends StatelessWidget {
  const TransactionListItem({
    super.key,
    required this.transaction,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    this.isSelected = false,
    this.onIconTap,
  });

  final TransactionModel transaction;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final bool isSelected;
  final VoidCallback? onIconTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isIncome = transaction.type == 'income';

    final color = transaction.categoryColor != null
        ? IconColorHelper.hexToColor(transaction.categoryColor)
        : (isIncome ? Colors.green : Colors.deepOrange);

    final icon = IconColorHelper.stringToIconData(transaction.categoryIcon);

    final l10n = AppLocalizations.of(context)!;

    return Card(
      // them vien mau khi dang dc chon
      shape: isSelected
        ?RoundedRectangleBorder(
        side: BorderSide(color: theme.colorScheme.primary, width: 2),
        borderRadius: BorderRadius.circular(24)
        ): null,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap, // xem details
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // boc icon de su kien rien
              GestureDetector(
                onTap: onIconTap,
                child: CircleAvatar(
                  radius: 24,
                  backgroundColor: isSelected
                    ? theme.colorScheme.primary
                    : color.withValues(alpha: 0.15),
                  child: isSelected
                    ? const Icon(Icons.check, color: Colors.white)
                    : Icon(icon, color: color, size: 24),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            transaction.categoryName ?? l10n.noCategories, // Chưa có danh mục
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TransactionTypeBadge(type: transaction.type),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      DateTimeHelper.formatTransactionDateTime(
                        transaction.transactionDate,
                      ),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${isIncome ? '+' : '-'}${CurrencyHelper.formatVnd(transaction.amount)}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: isIncome ? Colors.green.shade700 : Colors.deepOrange,
                ),
                textAlign: TextAlign.right,
              ),
            ],
          ),
        ),
      ),
    );
  }
}