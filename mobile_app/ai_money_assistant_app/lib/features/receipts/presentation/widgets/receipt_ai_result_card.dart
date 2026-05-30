import 'package:flutter/material.dart';

import '../../../../core/utils/currency_helper.dart';
import '../../../../core/utils/icon_color_helper.dart';
import '../../../categories/data/models/category_model.dart';
import '../../data/models/receipt_ai_result_model.dart';

class ReceiptAiResultCard extends StatelessWidget {
  const ReceiptAiResultCard({
    super.key,
    required this.aiResult,
    required this.categories,
    required this.selectedCategoryIds,
    required this.onCategoryChanged,
  });

  final ReceiptAiResultModel aiResult;
  final List<CategoryModel> categories;
  final Map<int, int?> selectedCategoryIds;
  final void Function(int index, int? categoryId) onCategoryChanged;

  @override
  Widget build(BuildContext context) {
    final expenseCategories =
    categories.where((item) => item.type == 'expense').toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              aiResult.merchantName ?? 'Hóa đơn',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Tổng tiền AI đọc được: ${CurrencyHelper.formatVnd(aiResult.totalAmount)}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            ...aiResult.splitItems.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;

              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color:
                    Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.suggestedTitle,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.note ?? item.suggestedCategoryName,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        CurrencyHelper.formatVnd(item.amount),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<int>(
                        value: selectedCategoryIds[index],
                        decoration: const InputDecoration(
                          labelText: 'Chọn danh mục',
                        ),
                        items: expenseCategories.map((category) {
                          final color =
                          IconColorHelper.hexToColor(category.color);
                          final icon =
                          IconColorHelper.stringToIconData(category.icon);

                          return DropdownMenuItem<int>(
                            value: category.id,
                            child: Row(
                              children: [
                                Icon(icon, color: color, size: 18),
                                const SizedBox(width: 8),
                                Expanded(child: Text(category.name)),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          onCategoryChanged(index, value);
                        },
                      ),
                    ],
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