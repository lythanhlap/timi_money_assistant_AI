import 'package:ai_money_assistant_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../../../categories/data/models/category_model.dart';
import '../../data/models/transaction_filter.dart';

class TransactionFilterBar extends StatelessWidget {
  const TransactionFilterBar({
    super.key,
    required this.filter,
    required this.categories,
    required this.onChanged,
    required this.onPickFromDate,
    required this.onPickToDate,
    required this.onClear,
  });

  final TransactionFilter filter;
  final List<CategoryModel> categories;
  final ValueChanged<TransactionFilter> onChanged;
  final VoidCallback onPickFromDate;
  final VoidCallback onPickToDate;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: filter.type,
                  decoration: InputDecoration(
                    labelText: l10n.type, // Loại
                  ),
                  items: [
                    DropdownMenuItem(
                      value: 'income',
                      child: Text(l10n.income), // Thu nhập
                    ),
                    DropdownMenuItem(
                      value: 'expense',
                      child: Text(l10n.expense), // Chi tiêu
                    ),
                  ],
                  onChanged: (value) {
                    onChanged(
                      filter.copyWith(
                        type: value,
                        clearCategoryId: true,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<int>(
                  isExpanded: true,
                  initialValue: filter.categoryId,
                  decoration: InputDecoration(
                    labelText: l10n.categories, // Danh mục
                  ),
                  items: categories
                      .map(
                        (item) => DropdownMenuItem<int>(
                      value: item.id,
                      child: Text(
                        item.name,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        softWrap: false,
                      ),
                    ),
                  ).toList(),
                  onChanged: (value) {
                    onChanged(filter.copyWith(categoryId: value));
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onPickFromDate,
                  icon: const Icon(Icons.date_range),
                  label: Text(filter.fromDate ?? l10n.from), // Từ ngày
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onPickToDate,
                  icon: const Icon(Icons.event),
                  label: Text(filter.toDate ?? l10n.to), // Đến ngày
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                onPressed: onClear,
                icon: const Icon(Icons.filter_alt_off),
                tooltip: l10n.clearFilter, // Xóa lọc
              ),
            ],
          ),
        ],
      ),
    );
  }
}