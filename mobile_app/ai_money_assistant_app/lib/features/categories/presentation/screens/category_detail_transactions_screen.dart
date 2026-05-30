import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/date_time_helper.dart';
import '../../../categories/data/models/category_model.dart';
import '../../../transactions/presentation/providers/transaction_list_provider.dart';
import '../../../transactions/presentation/widgets/transaction_list_item.dart';

class CategoryDetailTransactionsScreen extends ConsumerStatefulWidget {
  final CategoryModel category;
  const CategoryDetailTransactionsScreen({super.key, required this.category});

  @override
  ConsumerState<CategoryDetailTransactionsScreen> createState() => _CategoryDetailTransactionsScreenState();
}

class _CategoryDetailTransactionsScreenState extends ConsumerState<CategoryDetailTransactionsScreen> {
  // KHAI BÁO CÁC BIẾN ĐIỀU KHIỂN
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isFilterVisible = false; // Mặc định thu gọn bộ lọc
  int? _selectedYear = DateTime.now().year;
  int? _selectedMonth = DateTime.now().month;

  final List<int> _years = List.generate(5, (index) => DateTime.now().year - index);

  @override
  void initState() {
    super.initState();
    // Lắng nghe thay đổi ô tìm kiếm
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    setState(() {
      _selectedYear = DateTime.now().year;
      _selectedMonth = DateTime.now().month;
      _searchController.clear();
      _searchQuery = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final allTransactions = ref.watch(transactionListProvider).transactions;

    // LOGIC LỌC DỮ LIỆU
    final filteredList = allTransactions.where((t) {
      final tDate = DateTimeHelper.tryParse(t.transactionDate) ?? DateTime.now();

      // 1. Lọc theo Danh mục (Bắt buộc)
      final matchesCategory = t.categoryId == widget.category.id;

      // 2. Lọc theo từ khóa tìm kiếm (Tiêu đề)
      final matchesSearch = t.title.toLowerCase().contains(_searchQuery.toLowerCase());

      // 3. Lọc theo Năm
      final matchesYear = _selectedYear == null || tDate.year == _selectedYear;

      // 4. Lọc theo Tháng
      bool matchesMonth = true;
      if (_selectedMonth != null) {
        matchesMonth = tDate.month == _selectedMonth;
      } else {
        // Mặc định hiển thị 3 tháng gần nhất nếu chọn "Tất cả" ở tháng
        final threeMonthsAgo = DateTime.now().subtract(const Duration(days: 90));
        matchesMonth = tDate.isAfter(threeMonthsAgo);
      }

      return matchesCategory && matchesSearch && matchesYear && matchesMonth;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.name),
      ),
      body: Column(
        children: [
          // 1. THANH TÌM KIẾM CỐ ĐỊNH
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: SearchBar(
                    controller: _searchController,
                    hintText: "Tìm kiếm trong ${widget.category.name}...",
                    leading: const Icon(Icons.search),
                    elevation: WidgetStateProperty.all(0),
                    backgroundColor: WidgetStateProperty.all(
                      Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  onPressed: () => setState(() => _isFilterVisible = !_isFilterVisible),
                  icon: Icon(_isFilterVisible ? Icons.filter_list_off : Icons.filter_list),
                ),
              ],
            ),
          ),

          // 2. PHẦN BỘ LỌC THỜI GIAN CÓ THỂ THU GỌN
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: _isFilterVisible
                ? Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: Row(
                    children: [
                      Flexible(
                        flex: 2,
                        child: DropdownButtonFormField<int?>(
                          isExpanded: true,
                          value: _selectedYear,
                          decoration: const InputDecoration(
                            labelText: 'Năm',
                            contentPadding: EdgeInsets.symmetric(horizontal: 10),
                            border: OutlineInputBorder(),
                          ),
                          items: [
                            const DropdownMenuItem<int?>(value: null, child: Text('Tất cả')),
                            ..._years.map((year) => DropdownMenuItem<int?>(value: year, child: Text('$year'))),
                          ],
                          onChanged: (value) => setState(() => _selectedYear = value),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        flex: 3,
                        child: DropdownButtonFormField<int?>(
                          isExpanded: true,
                          value: _selectedMonth,
                          decoration: const InputDecoration(
                            labelText: 'Tháng',
                            contentPadding: EdgeInsets.symmetric(horizontal: 10),
                            border: OutlineInputBorder(),
                          ),
                          items: [
                            const DropdownMenuItem<int?>(
                              value: null,
                              child: Text('3 tháng gần nhất'),
                            ),
                            ...List.generate(12, (index) => DropdownMenuItem<int?>(
                              value: index + 1,
                              child: Text('Tháng ${index + 1}'),
                            )),
                          ],
                          onChanged: (value) => setState(() => _selectedMonth = value),
                        ),
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        onPressed: _clearFilters,
                        icon: const Icon(Icons.filter_alt_off_outlined),
                        tooltip: 'Xóa lọc',
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
              ],
            )
                : const SizedBox.shrink(),
          ),

          // 3. DANH SÁCH GIAO DỊCH
          Expanded(
            child: filteredList.isEmpty
                ? const Center(child: Text("Không có giao dịch nào phù hợp"))
                : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: filteredList.length,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.only(top: 8),
                child: TransactionListItem(
                  transaction: filteredList[index],
                  onTap: () {},
                  onEdit: () {},
                  onDelete: () {},
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}