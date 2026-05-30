import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/currency_helper.dart';
import '../../../../core/utils/icon_color_helper.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/dashboard_category_breakdown_item_model.dart';

class CategoryPieChartSection extends StatefulWidget {
  const CategoryPieChartSection({
    super.key,
    required this.title,
    required this.items,
    required this.month,
    required this.year,
  });

  final String title;
  final List<DashboardCategoryBreakdownItemModel> items;
  final int month;
  final int year;

  @override
  State<CategoryPieChartSection> createState() => _CategoryPieChartSectionState();
}

class _CategoryPieChartSectionState extends State<CategoryPieChartSection> {
  bool _isExpanded = false;
  int _touchedIndex = -1;

  static const List<Color> _fallbackColors = [
    Color(0xFF4F46E5),
    Color(0xFF06B6D4),
    Color(0xFFF97316),
    Color(0xFF10B981),
    Color(0xFFEF4444),
    Color(0xFFF59E0B),
    Color(0xFF8B5CF6),
    Color(0xFFEC4899),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final double total = widget.items.fold(0, (sum, item) => sum + item.totalAmount);

    // --- LOGIC GỘP NHÓM < 5% ---
    List<DashboardCategoryBreakdownItemModel> mainItems = [];
    double otherTotal = 0;

    for (var item in widget.items) {
      double percent = total > 0 ? (item.totalAmount / total) * 100 : 0;
      if (percent >= 5) {
        mainItems.add(item);
      } else {
        otherTotal += item.totalAmount;
      }
    }

    // Tạo danh sách hiển thị cho biểu đồ (gồm các mục chính + mục Khác nếu có)
    List<dynamic> chartDisplayItems = List.from(mainItems);
    if (otherTotal > 0) {
      chartDisplayItems.add({
        'name': 'Khác',
        'amount': otherTotal,
        'color': Colors.grey.shade400,
        'icon': 'more_horiz', // Icon dấu 3 chấm cho mục khác
      });
    }

    // Danh sách hiển thị bên dưới (vẫn giữ logic hien thi 5 muc dau)
    final listItems = _isExpanded ? widget.items : widget.items.take(5).toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 26), // Khoảng cách giữa tiêu đề và biểu đồ
            if (widget.items.isEmpty)
              const Center(child: Padding(padding: EdgeInsets.all(20), child: Text('Chưa có dữ liệu')))
            else ...[
              // PHẦN BIỂU ĐỒ
              SizedBox(
                height: 240,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(l10n.total, style: Theme.of(context).textTheme.labelSmall),
                        Text(
                          CurrencyHelper.formatVnd(total),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ],
                    ),
                    PieChart(
                      PieChartData(
                        pieTouchData: PieTouchData(
                          touchCallback: (event, touchResponse) {
                            setState(() {
                              if (!event.isInterestedForInteractions ||
                                  touchResponse == null ||
                                  touchResponse.touchedSection == null) {
                                _touchedIndex = -1;
                                return;
                              }
                              _touchedIndex = touchResponse.touchedSection!.touchedSectionIndex;

                              // Chỉ điều hướng nếu nhấn vào các mục chính
                              if (event is FlTapUpEvent && _touchedIndex < mainItems.length) {
                                _navigateToTransactions(mainItems[_touchedIndex]);
                              }
                            });
                          },
                        ),
                        centerSpaceRadius: 50,
                        sectionsSpace: 2,
                        sections: List.generate(chartDisplayItems.length, (index) {
                          final isTouched = index == _touchedIndex;
                          final dynamic data = chartDisplayItems[index];

                          double value = data is DashboardCategoryBreakdownItemModel
                              ? data.totalAmount : data['amount'];
                          Color color = data is DashboardCategoryBreakdownItemModel
                              ? (data.categoryColor != null ? IconColorHelper.hexToColor(data.categoryColor) : _fallbackColors[index % _fallbackColors.length])
                              : data['color'];

                          final String categoryName = (data is DashboardCategoryBreakdownItemModel
                              ? data.categoryName
                              : data['name'])
                              ?.toString() ?? 'Khác';

                          final String displayName = categoryName.length > 10
                              ? '${categoryName.substring(0, 10)}...'
                              : categoryName;

                          return PieChartSectionData(
                            value: value,
                            color: color,
                            radius: isTouched ? 70 : 60,
                            // bình thường ẩn, chạm/giữ thì hiện tên
                            showTitle: isTouched,
                            title: isTouched ? displayName : '',
                            titleStyle: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                            titlePositionPercentageOffset: 0.55,


                            // showTitle: false,
                            badgeWidget: _buildBadgeIcon(
                                data is DashboardCategoryBreakdownItemModel ? data.categoryIcon : data['icon'],
                                color,
                                isTouched
                            ),
                            badgePositionPercentageOffset: 1.35,
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // DANH SÁCH CHI TIẾT ( hiện đầy đủ từng hạng mục để người dùng xem kỹ)
              ...listItems.map((item) {
                final double percent = total > 0 ? (item.totalAmount / total) * 100 : 0;
                final color = item.categoryColor != null ? IconColorHelper.hexToColor(item.categoryColor) : Colors.indigo;
                return InkWell(
                  onTap: () => _navigateToTransactions(item),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Icon(IconColorHelper.stringToIconData(item.categoryIcon), color: color, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.categoryName ?? 'Khác', style: const TextStyle(fontWeight: FontWeight.w500)),
                              Text('${percent.toStringAsFixed(1)}%', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.grey)),
                            ],
                          ),
                        ),
                        Text(CurrencyHelper.formatVnd(item.totalAmount), style: const TextStyle(fontWeight: FontWeight.bold)),
                        const Icon(Icons.chevron_right, size: 16, color: Colors.grey),
                      ],
                    ),
                  ),
                );
              }),

              if (widget.items.length > 5)
                Center(
                  child: TextButton.icon(
                    onPressed: () => setState(() => _isExpanded = !_isExpanded),
                    icon: Icon(_isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down),
                    // label: Text(_isExpanded ? l10n.collapse : 'Xem thêm (${widget.items.length - 5})'),
                    label: Text(_isExpanded ? l10n.collapse : l10n.showMore(widget.items.length - 5)),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBadgeIcon(String? iconKey, Color color, bool isTouched) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: EdgeInsets.all(isTouched ? 6 : 4),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
        border: Border.all(color: color, width: 2),
      ),
      child: Icon(IconColorHelper.stringToIconData(iconKey), size: isTouched ? 18 : 14, color: color),
    );
  }

  void _navigateToTransactions(DashboardCategoryBreakdownItemModel item) {
    // context.push('/transactions', extra: {'categoryId': item.categoryId});
    final fromDate =
        '${widget.year}-${widget.month.toString().padLeft(2, '0')}-01';

    final lastDay = DateTime(widget.year, widget.month + 1, 0).day;

    final toDate =
        '${widget.year}-${widget.month.toString().padLeft(2, '0')}-${lastDay.toString().padLeft(2, '0')}';

    context.push(
      '/transactions',
      extra: {
        'categoryId': item.categoryId,
        'fromDate': fromDate,
        'toDate': toDate,
      },
    );
  }
}