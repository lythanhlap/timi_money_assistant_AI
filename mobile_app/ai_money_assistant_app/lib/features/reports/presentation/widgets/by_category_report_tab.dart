import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/currency_helper.dart';
import '../../../../core/utils/icon_color_helper.dart';
import '../../../transactions/presentation/widgets/transaction_list_item.dart';
import '../../data/models/report_by_category_item_model.dart';

import '../../../transactions/data/models/transaction_filter.dart';
import '../../../transactions/data/repositories/transaction_repository.dart';

class ByCategoryReportTab extends ConsumerStatefulWidget {
  const ByCategoryReportTab({
    super.key,
    required this.items,
    required this.type,
    required this.fromDate,
    required this.toDate,
    required this.onTypeChanged,
  });

  final List<ReportByCategoryItemModel> items;
  final String type;
  final String fromDate;
  final String toDate;
  final ValueChanged<String> onTypeChanged;

  @override
  ConsumerState<ByCategoryReportTab> createState() =>
      _ByCategoryReportTabState();
}

class _ByCategoryReportTabState extends ConsumerState<ByCategoryReportTab> {
  int touchedIndex = -1;
  bool expanded = false;

  final List<Color> _fallbackColors = const [
    Color(0xFF4F46E5),
    Color(0xFF06B6D4),
    Color(0xFFF97316),
    Color(0xFF10B981),
    Color(0xFFEF4444),
    Color(0xFFF59E0B),
    Color(0xFF8B5CF6),
    Color(0xFFEC4899),
  ];

  Future<void> _openTransactionsSheet(
      ReportByCategoryItemModel item,
      ) async {
    final categoryId = item.categoryId;

    if (categoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Danh mục này không có ID hợp lệ')),
      );
      return;
    }

    final future = ref.read(transactionRepositoryProvider).getAll(
      TransactionFilter(
        categoryId: categoryId,
        fromDate: widget.fromDate,
        toDate: widget.toDate,
      ),
    );

    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          minChildSize: 0.45,
          maxChildSize: 0.92,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.categoryName ?? 'Không xác định',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.fromDate} → ${widget.toDate}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: FutureBuilder(
                      future: future,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        if (snapshot.hasError) {
                          return Center(
                            child: Text(
                              'Không tải được danh sách giao dịch\n${snapshot.error}',
                              textAlign: TextAlign.center,
                            ),
                          );
                        }

                        final transactions = snapshot.data ?? [];

                        if (transactions.isEmpty) {
                          return const Center(
                            child: Text(
                              'Không có giao dịch nào trong danh mục này',
                            ),
                          );
                        }

                        return ListView.separated(
                          controller: scrollController,
                          itemCount: transactions.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final transaction = transactions[index];

                            return TransactionListItem(
                              transaction: transaction,
                              onTap: () {},
                              onEdit: () {},
                              onDelete: () {},
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _Header(
                type: widget.type,
                onTypeChanged: widget.onTypeChanged,
              ),
              const SizedBox(height: 12),
              const Text('Chưa có dữ liệu danh mục'),
            ],
          ),
        ),
      );
    }

    final total =
    widget.items.fold<double>(0, (sum, item) => sum + item.totalAmount);

    final selectedItem =
    touchedIndex >= 0 && touchedIndex < widget.items.length
        ? widget.items[touchedIndex]
        : _largestItem(widget.items);
    // set x danh muc hien thi ben duoi pie
    final visibleItems = expanded ? widget.items : widget.items.take(3).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Header(
              type: widget.type,
              onTypeChanged: widget.onTypeChanged,
            ),
            const SizedBox(height: 16),
            _SelectedCategoryHighlight(
              item: selectedItem,
              type: widget.type,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 240,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PieChart(
                    PieChartData(
                      centerSpaceRadius: 52,
                      sectionsSpace: 3,
                      pieTouchData: PieTouchData(
                        touchCallback: (event, response) {
                          setState(() {
                            if (!event.isInterestedForInteractions ||
                                response == null ||
                                response.touchedSection == null) {
                              touchedIndex = -1;
                              return;
                            }

                            touchedIndex =
                                response.touchedSection!.touchedSectionIndex;
                          });
                        },
                      ),
                      sections: List.generate(widget.items.length, (index) {
                        final item = widget.items[index];
                        final isTouched = index == touchedIndex;

                        final color = item.categoryColor != null
                            ? IconColorHelper.hexToColor(item.categoryColor)
                            : _fallbackColors[index % _fallbackColors.length];

                        final percent =
                        total > 0 ? (item.totalAmount / total) * 100 : 0;

                        return PieChartSectionData(
                          value: item.totalAmount,
                          color: color,
                          radius: isTouched ? 72 : 62,
                          title: percent >= 6
                              ? '${percent.toStringAsFixed(0)}%'
                              : '',
                          titleStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        );
                      }),
                    ),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOutCubic,
                  ),
                  Container(
                    width: 86,
                    height: 86,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Tổng',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          CurrencyHelper.formatVnd(total),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style:
                          Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ...visibleItems.map((item) {
              final color = item.categoryColor != null
                  ? IconColorHelper.hexToColor(item.categoryColor)
                  : Colors.indigo;

              final icon = IconColorHelper.stringToIconData(item.categoryIcon);
              final percent = total > 0 ? (item.totalAmount / total) * 100 : 0;

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _openTransactionsSheet(item),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color:
                      Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: color.withValues(alpha: 0.15),
                          child: Icon(icon, color: color, size: 18),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.categoryName ?? 'Không xác định',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${percent.toStringAsFixed(1)}%',
                                style: Theme.of(context).textTheme.labelMedium,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          CurrencyHelper.formatVnd(item.totalAmount),
                          style:
                          Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            // set x danh muc hien thi ben duoi pie
            if (widget.items.length > 3)
              Align(
                child: TextButton.icon(
                  onPressed: () {
                    setState(() {
                      expanded = !expanded;
                    });
                  },
                  icon: Icon(
                    expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                  ),
                  label: Text(expanded ? 'Thu gọn' : 'Xem thêm'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  ReportByCategoryItemModel _largestItem(
      List<ReportByCategoryItemModel> items,
      ) {
    final sortedItems = [...items]
      ..sort((a, b) => b.totalAmount.compareTo(a.totalAmount));
    return sortedItems.first;
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.type,
    required this.onTypeChanged,
  });

  final String type;
  final ValueChanged<String> onTypeChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Phân bổ theo danh mục',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        SizedBox(
          width: 140,
          child: DropdownButtonFormField<String>(
            value: type,
            decoration: const InputDecoration(
              isDense: true,
              labelText: 'Loại',
            ),
            items: const [
              DropdownMenuItem(
                value: 'expense',
                child: Text('Chi tiêu'),
              ),
              DropdownMenuItem(
                value: 'income',
                child: Text('Thu nhập'),
              ),
            ],
            onChanged: (value) {
              if (value != null) onTypeChanged(value);
            },
          ),
        ),
      ],
    );
  }
}

class _SelectedCategoryHighlight extends StatelessWidget {
  const _SelectedCategoryHighlight({
    required this.item,
    required this.type,
  });

  final ReportByCategoryItemModel item;
  final String type;

  @override
  Widget build(BuildContext context) {
    final color = item.categoryColor != null
        ? IconColorHelper.hexToColor(item.categoryColor)
        : Colors.indigo;

    final icon = IconColorHelper.stringToIconData(item.categoryIcon);
    final label = type == 'income' ? 'Đã thu' : 'Đã chi';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.18),
            color.withValues(alpha: 0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: color.withValues(alpha: 0.20),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: color.withValues(alpha: 0.18),
            child: Icon(
              icon,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  item.categoryName ?? 'Không xác định',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            CurrencyHelper.formatVnd(item.totalAmount),
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}