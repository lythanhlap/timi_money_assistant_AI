import 'package:flutter/material.dart';

import '../../../../core/utils/icon_color_helper.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/category_model.dart';

class CategoryListItem extends StatelessWidget {
  const CategoryListItem({
    super.key,
    required this.category,
    required this.onEdit,
    required this.onDelete,
  });

  final CategoryModel category;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isIncome = category.type == 'income';
    final iconData = IconColorHelper.stringToIconData(category.icon);
    final color = IconColorHelper.hexToColor(category.color);

    final l10n = AppLocalizations.of(context)!;

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(
            iconData,
            color: color,
          ),
        ),
        title: Text(category.name),
        subtitle: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: isIncome
                    ? Colors.green.withValues(alpha: 0.12)
                    : Colors.orange.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                // isIncome ? 'Thu nhập' : 'Chi tiêu',
                isIncome ? l10n.income : l10n.expense,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: isIncome ? Colors.green : Colors.orange,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (category.icon != null && category.icon!.isNotEmpty) ...[
              const SizedBox(width: 8),
              // category_name
              // Flexible(
              //   child: Text(
              //     category.icon!,
              //     overflow: TextOverflow.ellipsis,
              //   ),
              // ),
            ],
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') onEdit();
            if (value == 'delete') onDelete();
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'edit',
              child: Text(l10n.edit), // Chỉnh sửa
            ),
            PopupMenuItem(
              value: 'delete',
              child: Text(l10n.delete), // Xóa
            ),
          ],
        ),
      ),
    );
  }
}