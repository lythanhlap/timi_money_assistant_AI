import 'package:flutter/material.dart';

import '../../../../core/utils/currency_helper.dart';
import '../../../../core/utils/icon_color_helper.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/top_expense_category_model.dart';

class TopCategoriesSection extends StatelessWidget {
  const TopCategoriesSection({
    super.key,
    required this.items,
  });

  final List<TopExpenseCategoryModel> items;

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
              // 'Top danh mục chi tiêu',
              l10n.topExpenseCategories,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                // child: Text('Chưa có dữ liệu chi tiêu theo danh mục'),
                child: Text(l10n.noExpenseCategoryData),
              )
            else
              ...items.map((item) {
                final color = item.categoryColor != null
                    ? IconColorHelper.hexToColor(item.categoryColor)
                    : Colors.deepOrange;
                final icon = IconColorHelper.stringToIconData(item.categoryIcon);

                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: color.withValues(alpha: 0.15),
                    child: Icon(icon, color: color),
                  ),
                  title: Text(item.categoryName ?? l10n.notDetermined),
                  trailing: Text(
                    CurrencyHelper.formatVnd(item.totalAmount),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Colors.deepOrange,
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