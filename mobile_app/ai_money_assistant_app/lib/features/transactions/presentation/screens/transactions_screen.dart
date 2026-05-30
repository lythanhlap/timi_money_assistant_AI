import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:flutter_vibrate/flutter_vibrate.dart';
import 'package:go_router/go_router.dart';
import 'package:vibration/vibration.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../categories/presentation/providers/category_provider.dart';
import '../../data/models/transaction_filter.dart';
import '../../data/models/transaction_model.dart';
import '../providers/transaction_form_provider.dart';
import '../providers/transaction_list_provider.dart';
import '../widgets/transaction_filter_bar.dart';
import '../widgets/transaction_list_item.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key, this.fromBottomNav = false});

  final bool fromBottomNav;

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> with SingleTickerProviderStateMixin{
  final TextEditingController _searchController = TextEditingController();
  bool _isFilterVisible = false;// mac dinh thu gon
  // luu id cac item da chon
  final Set<int> _selectedIds = {};


  void _toggleSelection(int id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  // @override
  // void initState() {
  //   super.initState();
  //
  //   _searchController.addListener(() {
  //     setState(() {});
  //   });
  //
  //   Future.microtask(() async {
  //     await ref.read(categoryProvider.notifier).fetchCategories();
  //     await ref.read(transactionListProvider.notifier).fetchTransactions();
  //   });
  // }

  @override
  void initState() {
    super.initState();

    _searchController.addListener(() {
      setState(() {});
    });

    Future.microtask(() async {
      await ref.read(categoryProvider.notifier).fetchCategories();

      final extra =
      GoRouterState.of(context).extra as Map<String, dynamic>?;

      final categoryId = extra?['categoryId'];
      final fromDate = extra?['fromDate'];
      final toDate = extra?['toDate'];

      if (categoryId != null || fromDate != null || toDate != null) {
        //có filter từ dashboard
        setState(() {
          _isFilterVisible = true;
        });
        await ref.read(transactionListProvider.notifier).applyAndFetch(
          TransactionFilter(
            categoryId: categoryId,
            fromDate: fromDate,
            toDate: toDate,
          ),
        );
      } else {
        await ref.read(transactionListProvider.notifier).fetchTransactions();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _pickFromDate() async {
    final currentFilter = ref.read(transactionListProvider).filter;
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked == null) return;

    final value =
        '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';

    await ref.read(transactionListProvider.notifier).applyAndFetch(
      currentFilter.copyWith(fromDate: value),
    );
  }

  Future<void> _pickToDate() async {
    final currentFilter = ref.read(transactionListProvider).filter;
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked == null) return;

    final value =
        '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';

    await ref.read(transactionListProvider.notifier).applyAndFetch(
      currentFilter.copyWith(toDate: value),
    );
  }

  Future<void> _goCreate() async {
    final result = await context.push('/transactions/create');
    if (result == true) {
      await ref.read(transactionListProvider.notifier).fetchTransactions();
    }
  }

  Future<void> _goEdit(TransactionModel transaction) async {
    final result = await context.push(
      '/transactions/edit',
      extra: transaction,
    );
    if (result == true) {
      await ref.read(transactionListProvider.notifier).fetchTransactions();
    }
  }

  Future<void> _goDetail(TransactionModel transaction) async {
    final result = await context.push(
      '/transactions/detail',
      extra: transaction,
    );
    if (result == true) {
      await ref.read(transactionListProvider.notifier).fetchTransactions();
    }
  }

  Future<void> _confirmDelete(TransactionModel transaction) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteTransaction),
        content: Text(
          // 'Bạn có chắc muốn xóa giao dịch "${transaction.title}" không?',
          l10n.confirmDeleteTransaction(transaction.title),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    ) ??
        false;

    if (!ok) return;

    final success =
    await ref.read(transactionFormProvider.notifier).delete(transaction.id);

    if (!mounted) return;

    final formState = ref.read(transactionFormProvider);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? (formState.successMessage ?? l10n.deleteSuccess)
              : (formState.errorMessage ?? l10n.deleteFailed),
        ),
      ),
    );

    if (success) {
      await ref.read(transactionListProvider.notifier).fetchTransactions();
    }
  }

  Future<void> _handleLongPress(TransactionModel transaction) async {
    final hasVibrator = await Vibration.hasVibrator() ?? false;
    final l10n = AppLocalizations.of(context)!;
    if (hasVibrator) {
      await Vibration.vibrate(
        duration: 80,
        amplitude: 180,
      );
    }
    if (!mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: Text(l10n.edit),
                onTap: () {
                  Navigator.pop(context);
                  _goEdit(transaction);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red,),
                title: Text(l10n.delete, ),
                onTap: () {
                  Navigator.pop(context);
                  _confirmDelete(transaction);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // xoa da chon
  Future<void> _confirmDeleteSelected() async {
    if (_selectedIds.isEmpty) return;
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteTransaction),
        content: Text(
          // 'Bạn có chắc muốn xóa ${_selectedIds.length} giao dịch đã chọn không?',
          l10n.confirmDeleteSelectedTransactions(_selectedIds.length),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    ) ??
        false;

    if (!ok) return;

    final ids = _selectedIds.toList();

    for (final id in ids) {
      await ref.read(transactionFormProvider.notifier).delete(id);
    }

    if (!mounted) return;

    setState(() {
      _selectedIds.clear();
    });

    await ref.read(transactionListProvider.notifier).fetchTransactions();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        // content: Text('Đã xóa ${ids.length} giao dịch'),
        content: Text(l10n.deletedTransactions(ids.length)),
      ),
    );
  }

  Widget _buildSearchBar(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          ref.read(transactionListProvider.notifier).updateSearchKeyword(value);
        },
        decoration: InputDecoration(
          hintText: l10n.searchByTitleOrNote,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isEmpty
              ? null
              : IconButton(
            onPressed: () {
              _searchController.clear();
              ref
                  .read(transactionListProvider.notifier)
                  .updateSearchKeyword('');
              setState(() {});
            },
            icon: const Icon(Icons.close),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(transactionListProvider);
    final notifier = ref.read(transactionListProvider.notifier);
    final groups = notifier.groupedTransactions;
    final categories = ref.watch(categoryProvider).categories;

    final filteredCategories = state.filter.type == null
        ? categories
        : categories.where((e) => e.type == state.filter.type).toList();

    // ktra bo loc
    final bool isFilterActive = state.filter.type != null ||
        state.filter.categoryId != null ||
        state.filter.fromDate != null ||
        state.filter.toDate != null;

    // select all
    final allTransactions = state.transactions;

    final l10n = AppLocalizations.of(context)!;

    String groupLabel(String key) {
      switch (key) {
        case 'today':
          return l10n.today;
        case 'yesterday':
          return l10n.yesterday;
        case 'thisWeek':
          return l10n.thisWeek;
        case 'older':
        default:
          return l10n.older;
      }
    }

    return Scaffold(
      appBar: AppBar(
        // title: const Text('Giao dịch'),
        // title: Text(_selectedIds.isEmpty ? l10n.transactions : 'Đã chọn ${_selectedIds.length}'),
        title: Text(_selectedIds.isEmpty ? l10n.transactions : l10n.selectedCount(_selectedIds.length)),
        actions: [
          // select all button/unselect all button khi chon it nhat 1 giao dich
          if(allTransactions.isNotEmpty && _selectedIds.isNotEmpty)
            TextButton.icon(
                onPressed: (){
                  setState(() {
                    if (_selectedIds.length == allTransactions.length) {
                      _selectedIds.clear();
                    } else {
                      _selectedIds.addAll(allTransactions.map((t) => t.id));
                    }
                  });
                },
                icon: Icon(
                  _selectedIds.length == allTransactions.length
                      ? Icons.check_box_outlined
                      : Icons.library_add_check_outlined,
                  size: 20,
                ),
                label: Text(
                  _selectedIds.length < allTransactions.length
                      ? l10n.selectAll // Chọn tất cả
                      : l10n.unselectAll, // Bỏ chọn tất cả
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
            ),
          if (_selectedIds.isNotEmpty)
            IconButton(
              onPressed: _confirmDeleteSelected,
              icon: const Icon(Icons.delete_outline),
              tooltip: l10n.deleteSelectedTransactionsTooltip, //'Xóa giao dịch đã chọn'
            ),
          IconButton(
            onPressed: () => setState(() => _isFilterVisible = !_isFilterVisible),
            icon: Badge(
              isLabelVisible: isFilterActive, // Hiện dấu chấm nếu có lọc
              child: Icon(_isFilterVisible ? Icons.filter_list_off : Icons.filter_list),
            ),
            tooltip: l10n.filter, //'Bộ lọc'
          ),
        ],
      ),
      // floatingActionButton: FloatingActionButton.extended(
      //   onPressed: _goCreate,
      //   icon: const Icon(Icons.add),
      //   label: const Text('Thêm'),
      // ),

      // floatingActionButton: Padding(
      //   padding: const EdgeInsets.only(bottom: 96),
      //   child: FloatingActionButton.extended(
      //     onPressed: _goCreate,
      //     icon: const Icon(Icons.add),
      //     label: const Text('Thêm'),
      //   ),
      // ),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(
          bottom: widget.fromBottomNav ? 96 : 0,
        ),
        child: FloatingActionButton.extended(
          onPressed: _goCreate,
          icon: const Icon(Icons.add),
          label: Text(l10n.add), // Thêm
        ),
      ),

      body: Column(
        children: [
          _buildSearchBar(l10n),
          AnimatedSize(
            duration: const Duration(milliseconds: 380),
            curve: Curves.easeInOut,
            child: _isFilterVisible
                ? Column(
              children: [
                // _buildSearchBar(),
                TransactionFilterBar(
                  filter: state.filter,
                  categories: filteredCategories,
                  onChanged: (TransactionFilter filter) async {
                    await ref.read(transactionListProvider.notifier).applyAndFetch(filter);
                  },
                  onPickFromDate: _pickFromDate,
                  onPickToDate: _pickToDate,
                  onClear: () async {
                    _searchController.clear();
                    ref.read(transactionListProvider.notifier).updateSearchKeyword('');
                    await ref.read(transactionListProvider.notifier).clearFilters();
                  },
                ),
                // const Divider(height: 1),
              ],
            ) : const SizedBox.shrink(), // Thu gọn hoàn toàn khi false
          ),

          // TransactionFilterBar(
          //   filter: state.filter,
          //   categories: filteredCategories,
          //   onChanged: (TransactionFilter filter) async {
          //     await ref
          //         .read(transactionListProvider.notifier)
          //         .applyAndFetch(filter);
          //   },
          //   onPickFromDate: _pickFromDate,
          //   onPickToDate: _pickToDate,
          //   onClear: () async {
          //     _searchController.clear();
          //     ref.read(transactionListProvider.notifier).updateSearchKeyword('');
          //     await ref.read(transactionListProvider.notifier).clearFilters();
          //   },
          // ),
          Expanded(
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : groups.isEmpty
                ? Center(
              child: Text(l10n.noMatchingTransactions), // 'Không có giao dịch phù hợp'
            )
                : RefreshIndicator(
              onRefresh: () => ref
                  .read(transactionListProvider.notifier)
                  .fetchTransactions(),
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                itemCount: groups.length,
                itemBuilder: (context, groupIndex) {
                  final group = groups[groupIndex];

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding:
                        const EdgeInsets.fromLTRB(4, 12, 4, 10),
                        child: Text(
                          // group.label,
                          groupLabel(group.label),
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      ...group.items.map(
                            (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: GestureDetector(
                            onLongPress: () => _handleLongPress(item),
                            child: TransactionListItem(
                              transaction: item,
                              onTap: () => _goDetail(item),
                              onEdit: () => _goEdit(item),
                              onDelete: () => _confirmDelete(item),
                              // select item
                              isSelected: _selectedIds.contains(item.id),
                              onIconTap: (){
                                setState(() {
                                  if (_selectedIds.contains(item.id)) {
                                    _selectedIds.remove(item.id);
                                  } else {
                                    _selectedIds.add(item.id);
                                  }
                                });
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );

  }
}