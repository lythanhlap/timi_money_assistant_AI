import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/utils/currency_helper.dart';
import '../../../../core/utils/date_time_helper.dart';
import '../../../../core/utils/icon_color_helper.dart';
import '../../../assistant/presentation/models/assistant_transaction_ui_model.dart';
import '../../../categories/data/models/category_model.dart';
import '../../../categories/presentation/providers/category_provider.dart';
import '../../../transactions/data/models/transaction_model.dart';
import '../../../transactions/presentation/providers/transaction_list_provider.dart';
import '../../data/models/create_receipt_transaction_request.dart';
import '../../data/models/create_split_transactions_request.dart';
import '../../data/models/receipt_ai_result_model.dart';
import '../../data/models/receipt_model.dart';
import '../providers/receipt_ai_settings_provider.dart';
import '../providers/receipt_provider.dart';

class ReceiptScanScreen extends ConsumerStatefulWidget {
  const ReceiptScanScreen({super.key});

  @override
  ConsumerState<ReceiptScanScreen> createState() => _ReceiptScanScreenState();
}

class _ReceiptScanScreenState extends ConsumerState<ReceiptScanScreen> {
  final ImagePicker _picker = ImagePicker();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _messageController = TextEditingController();

  final List<_ReceiptChatMessage> _messages = [];
  final Map<int, int?> _selectedCategoryIds = {};

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      ref.read(categoryProvider.notifier).fetchCategories();
      ref.read(receiptProvider.notifier).clear();

      setState(() {
        _messages.add(
          const _ReceiptChatMessage.assistant(
            text:
                'Chao ban! Minh co the doc hoa don, tach giao dich va tao transaction ngay trong man nay.',
          ),
        );
      });
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 150), () {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    });
  }

  Future<void> _openSettings() async {
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) {
        return Consumer(
          builder: (context, ref, _) {
            final settings = ref.watch(receiptAiSettingsProvider);
            final notifier = ref.read(receiptAiSettingsProvider.notifier);

            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Cai dat Receipt AI',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    value: settings.splitReceipt,
                    onChanged: notifier.setSplitReceipt,
                    title: const Text('Tach hoa don theo danh muc'),
                    subtitle: const Text(
                      'Bat de AI chia hoa don thanh nhieu giao dich.',
                    ),
                  ),
                  SwitchListTile(
                    value: settings.confirmBeforeSave,
                    onChanged: notifier.setConfirmBeforeSave,
                    title: const Text('Xac nhan truoc khi luu'),
                    subtitle: const Text(
                      'Bat de xem lai ket qua truoc khi tao giao dich.',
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

  Future<void> _pickAndScan(ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1600,
    );

    if (picked == null) return;

    final settings = ref.read(receiptAiSettingsProvider);

    setState(() {
      _messages.add(
        _ReceiptChatMessage.user(
          text: source == ImageSource.camera
              ? 'Toi vua chup mot hoa don'
              : 'Toi vua chon mot anh hoa don',
        ),
      );
      _messages.add(
        const _ReceiptChatMessage.assistant(
          text: 'Minh dang doc hoa don bang AI, doi minh mot chut nhe...',
          isLoading: true,
        ),
      );
    });
    _scrollToBottom();

    _selectedCategoryIds.clear();

    if (settings.splitReceipt) {
      await ref.read(receiptProvider.notifier).scanSplit(picked.path);
    } else {
      await ref.read(receiptProvider.notifier).scanSingle(picked.path);
    }

    if (!mounted) return;

    final state = ref.read(receiptProvider);

    setState(() {
      _messages.removeWhere((message) => message.isLoading);
    });

    if (state.errorMessage != null) {
      setState(() {
        _messages.add(
          _ReceiptChatMessage.assistant(
            text: state.errorMessage!,
          ),
        );
      });
      _scrollToBottom();
      return;
    }

    final receipt = state.scannedReceipt;
    if (receipt == null) return;

    _autoSelectCategories(receipt);

    if (settings.confirmBeforeSave) {
      setState(() {
        _messages.add(
          _ReceiptChatMessage.receiptResult(receipt: receipt),
        );
      });
    } else {
      setState(() {
        _messages.add(
          const _ReceiptChatMessage.assistant(
            text: 'AI da doc xong hoa don. Minh se tu luu giao dich cho ban.',
          ),
        );
      });

      await _saveReceiptResult(receipt);
    }

    _scrollToBottom();
  }

  void _autoSelectCategories(ReceiptModel receipt) {
    final categories = ref.read(categoryProvider).categories;
    final aiResult = receipt.aiResult;
    if (aiResult == null) return;

    for (var i = 0; i < aiResult.splitItems.length; i++) {
      _selectedCategoryIds[i] = _findCategoryId(
        categories,
        aiResult.splitItems[i].suggestedCategoryName,
      );
    }
  }

  Future<void> _saveReceiptResult(ReceiptModel receipt) async {
    final settings = ref.read(receiptAiSettingsProvider);
    final aiResult = receipt.aiResult;

    if (aiResult == null) return;

    await _resolveMissingCategories(aiResult);

    if (settings.splitReceipt) {
      await _createSplitTransactions(receipt, aiResult);
    } else {
      await _createSingleTransaction(receipt, aiResult);
    }
  }

  Future<void> _resolveMissingCategories(ReceiptAiResultModel aiResult) async {
    for (final entry in aiResult.splitItems.asMap().entries) {
      final index = entry.key;
      final item = entry.value;

      if (_selectedCategoryIds[index] != null) continue;

      final createdCategoryId = await _suggestCreateCategory(
        itemIndex: index,
        suggestedName: item.suggestedCategoryName,
        transactionTitle: item.suggestedTitle,
      );

      if (!mounted) return;

      if (createdCategoryId != null) {
        setState(() {
          _selectedCategoryIds[index] = createdCategoryId;
        });
      }
    }
  }

  Future<int?> _suggestCreateCategory({
    required int itemIndex,
    required String suggestedName,
    required String transactionTitle,
  }) async {
    final controller = TextEditingController(
      text: _buildSuggestedCategoryName(suggestedName, transactionTitle),
    );

    final action = await showDialog<_MissingCategoryAction>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Chua co danh muc phu hop'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Giao dich "${transactionTitle.trim().isEmpty ? 'Moi giao dich' : transactionTitle}" chua khop voi danh muc da co.',
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Ten danh muc moi',
                  hintText: 'Vi du: An uong, Di chuyen...',
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Neu khong tao moi, giao dich nay se de la Unknown.',
                style: Theme.of(dialogContext).textTheme.bodySmall,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(_MissingCategoryAction.unknown);
              },
              child: const Text('De Unknown'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(_MissingCategoryAction.create);
              },
              child: const Text('Tao danh muc'),
            ),
          ],
        );
      },
    );

    if (action != _MissingCategoryAction.create) {
      return null;
    }

    final categoryName = controller.text.trim().isEmpty
        ? _buildSuggestedCategoryName(suggestedName, transactionTitle)
        : controller.text.trim();

    final success = await ref.read(categoryProvider.notifier).createCategory(
          name: categoryName,
          type: 'expense',
          icon: _suggestCategoryIcon(categoryName),
          color: _suggestCategoryColor(itemIndex),
        );

    if (!mounted) return null;

    final categoryState = ref.read(categoryProvider);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? (categoryState.successMessage ?? 'Da tao danh muc moi')
              : (categoryState.errorMessage ?? 'Tao danh muc that bai'),
        ),
      ),
    );

    if (!success) {
      return null;
    }

    final created = _findCategoryByName(
      categoryState.categories,
      categoryName,
    );
    return created?.id;
  }

  Future<void> _createSingleTransaction(
    ReceiptModel receipt,
    ReceiptAiResultModel aiResult,
  ) async {
    final now = DateTime.now();
    final transactionDate = DateTimeHelper.toBackendDateTime(now);
    final firstItem =
        aiResult.splitItems.isNotEmpty ? aiResult.splitItems.first : null;

    final request = CreateReceiptTransactionRequest(
      receiptScanId: receipt.id,
      categoryId: _selectedCategoryIds[0],
      type: 'expense',
      amount: aiResult.totalAmount,
      title: firstItem?.suggestedTitle ??
          aiResult.merchantName ??
          'Chi tieu tu hoa don',
      note: firstItem?.note ?? 'Tao tu dong tu Receipt AI',
      transactionDate: transactionDate,
    );

    final createdTransactions = [
      _buildCreatedTransaction(
        amount: aiResult.totalAmount,
        categoryId: _selectedCategoryIds[0],
        note: firstItem?.note ?? 'Tao tu dong tu Receipt AI',
        title: firstItem?.suggestedTitle ??
            aiResult.merchantName ??
            'Chi tieu tu hoa don',
        transactionDate: transactionDate,
      ),
    ];

    final success = await ref
        .read(receiptProvider.notifier)
        .createTransactionFromReceipt(request);

    await _afterSave(
      success,
      createdTransactions: createdTransactions,
    );
  }

  Future<void> _createSplitTransactions(
    ReceiptModel receipt,
    ReceiptAiResultModel aiResult,
  ) async {
    final now = DateTime.now();
    final transactionDate = DateTimeHelper.toBackendDateTime(now);

    final request = CreateSplitTransactionsRequest(
      receiptScanId: receipt.id,
      transactions: aiResult.splitItems.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;

        return CreateSplitTransactionItemRequest(
          categoryId: _selectedCategoryIds[index],
          type: 'expense',
          amount: item.amount,
          title: item.suggestedTitle,
          note: item.note,
          transactionDate: transactionDate,
        );
      }).toList(),
    );

    final createdTransactions = aiResult.splitItems.asMap().entries.map((entry) {
      final index = entry.key;
      final item = entry.value;

      return _buildCreatedTransaction(
        amount: item.amount,
        categoryId: _selectedCategoryIds[index],
        note: item.note,
        title: item.suggestedTitle,
        transactionDate: transactionDate,
      );
    }).toList();

    final success = await ref
        .read(receiptProvider.notifier)
        .createSplitTransactions(request);

    await _afterSave(
      success,
      createdTransactions: createdTransactions,
    );
  }

  TransactionModel _buildCreatedTransaction({
    required double amount,
    required int? categoryId,
    required String? note,
    required String title,
    required String transactionDate,
  }) {
    final category = _findCategoryById(
      ref.read(categoryProvider).categories,
      categoryId,
    );

    return TransactionModel(
      id: DateTime.now().microsecondsSinceEpoch,
      userId: 0,
      categoryId: category?.id,
      type: 'expense',
      amount: amount,
      title: title,
      note: note,
      transactionDate: transactionDate,
      inputMethod: 'receipt_ai',
      categoryName: category?.name ?? 'Unknown',
      categoryIcon: category?.icon ?? 'receipt_long',
      categoryColor: category?.color ?? '#94A3B8',
    );
  }

  int? _findCategoryId(List<CategoryModel> categories, String suggestedName) {
    final normalized = suggestedName.toLowerCase().trim();
    if (normalized.isEmpty) return null;

    final matches = categories.where((category) {
      if (category.type != 'expense') return false;
      final categoryName = category.name.toLowerCase().trim();
      return categoryName.contains(normalized) ||
          normalized.contains(categoryName);
    }).toList();

    return matches.isNotEmpty ? matches.first.id : null;
  }

  CategoryModel? _findCategoryById(List<CategoryModel> categories, int? id) {
    if (id == null) return null;
    for (final category in categories) {
      if (category.id == id) return category;
    }
    return null;
  }

  CategoryModel? _findCategoryByName(
    List<CategoryModel> categories,
    String name,
  ) {
    final normalized = name.toLowerCase().trim();

    for (final category in categories) {
      if (category.type != 'expense') continue;
      if (category.name.toLowerCase().trim() == normalized) {
        return category;
      }
    }

    return null;
  }

  String _buildSuggestedCategoryName(String suggestedName, String title) {
    final cleanedSuggested = suggestedName.trim();
    if (cleanedSuggested.isNotEmpty) return cleanedSuggested;

    final cleanedTitle = title.trim();
    if (cleanedTitle.isNotEmpty) return cleanedTitle;

    return 'Danh muc moi';
  }

  String _suggestCategoryIcon(String value) {
    final normalized = value.toLowerCase();

    if (normalized.contains('an') ||
        normalized.contains('uong') ||
        normalized.contains('food')) {
      return 'restaurant';
    }

    if (normalized.contains('xe') ||
        normalized.contains('di chuyen') ||
        normalized.contains('transport')) {
      return 'directions_car';
    }

    if (normalized.contains('mua') ||
        normalized.contains('sam') ||
        normalized.contains('shop')) {
      return 'shopping_bag';
    }

    return 'category';
  }

  String _suggestCategoryColor(int index) {
    const colors = [
      '#F97316',
      '#14B8A6',
      '#8B5CF6',
      '#3B82F6',
      '#EF4444',
      '#F59E0B',
    ];
    return colors[index % colors.length];
  }

  Future<void> _afterSave(
    bool success, {
    required List<TransactionModel> createdTransactions,
  }) async {
    final state = ref.read(receiptProvider);

    if (success) {
      await ref.read(transactionListProvider.notifier).fetchTransactions();

      if (!mounted) return;

      final uiTransactions = createdTransactions.map((transaction) {
        return AssistantTransactionUiModel(
          title: transaction.title,
          subtitle: transaction.categoryName ?? 'Unknown',
          amount: transaction.amount,
          type: transaction.type,
          categoryName: transaction.categoryName ?? 'Unknown',
          categoryIcon: transaction.categoryIcon ?? 'receipt_long',
          categoryColor: transaction.categoryColor ?? '#94A3B8',
        );
      }).toList();

      Navigator.of(context).pop(uiTransactions);
      return;
    } else {
      setState(() {
        _messages.add(
          _ReceiptChatMessage.assistant(
            text: state.errorMessage ?? 'Luu giao dich that bai.',
          ),
        );
      });
    }

    _scrollToBottom();
  }

  Future<void> _sendTextMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    _messageController.clear();

    setState(() {
      _messages.add(_ReceiptChatMessage.user(text: text));
      _messages.add(
        const _ReceiptChatMessage.assistant(
          text:
              'Man nay uu tien xu ly receipt. Ban bam camera hoac gallery de gui hoa don nhe.',
        ),
      );
    });

    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final receiptState = ref.watch(receiptProvider);
    final categories = ref.watch(categoryProvider).categories;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Receipt AI'),
        actions: [
          IconButton(
            onPressed: _openSettings,
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];

                if (message.receipt != null) {
                  return _ReceiptResultBubble(
                    receipt: message.receipt!,
                    categories: categories,
                    selectedCategoryIds: _selectedCategoryIds,
                    onCategoryChanged: (itemIndex, categoryId) {
                      setState(() {
                        _selectedCategoryIds[itemIndex] = categoryId;
                      });
                    },
                    isSaving: receiptState.isSaving,
                    onSave: () => _saveReceiptResult(message.receipt!),
                  );
                }

                if (message.transactions != null) {
                  return _CreatedTransactionsBubble(
                    transactions: message.transactions!,
                  );
                }

                return _ChatBubble(message: message);
              },
            ),
          ),
          _InputBar(
            controller: _messageController,
            isBusy: receiptState.isScanning || receiptState.isSaving,
            onCamera: () => _pickAndScan(ImageSource.camera),
            onGallery: () => _pickAndScan(ImageSource.gallery),
            onSend: _sendTextMessage,
          ),
        ],
      ),
    );
  }
}

enum _MissingCategoryAction {
  create,
  unknown,
}

class _ReceiptChatMessage {
  final String? text;
  final bool isUser;
  final bool isLoading;
  final ReceiptModel? receipt;
  final List<TransactionModel>? transactions;

  const _ReceiptChatMessage({
    this.text,
    required this.isUser,
    this.isLoading = false,
    this.receipt,
    this.transactions,
  });

  const _ReceiptChatMessage.user({
    required String text,
  }) : this(
          text: text,
          isUser: true,
        );

  const _ReceiptChatMessage.assistant({
    required String text,
    bool isLoading = false,
  }) : this(
          text: text,
          isUser: false,
          isLoading: isLoading,
        );

  const _ReceiptChatMessage.receiptResult({
    required ReceiptModel receipt,
  }) : this(
          isUser: false,
          receipt: receipt,
        );

  const _ReceiptChatMessage.createdTransactions({
    required List<TransactionModel> transactions,
  }) : this(
          isUser: false,
          transactions: transactions,
        );
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({
    required this.message,
  });

  final _ReceiptChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.76,
        ),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: isUser
              ? Theme.of(context).colorScheme.primaryContainer
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(18).copyWith(
            bottomLeft: isUser ? null : const Radius.circular(4),
            bottomRight: isUser ? const Radius.circular(4) : null,
          ),
        ),
        child: message.isLoading
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(message.text ?? 'Dang xu ly...'),
                  ),
                ],
              )
            : Text(message.text ?? ''),
      ),
    );
  }
}

class _ReceiptResultBubble extends StatelessWidget {
  const _ReceiptResultBubble({
    required this.receipt,
    required this.categories,
    required this.selectedCategoryIds,
    required this.onCategoryChanged,
    required this.isSaving,
    required this.onSave,
  });

  final ReceiptModel receipt;
  final List<CategoryModel> categories;
  final Map<int, int?> selectedCategoryIds;
  final void Function(int index, int? categoryId) onCategoryChanged;
  final bool isSaving;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final aiResult = receipt.aiResult;
    if (aiResult == null) return const SizedBox.shrink();

    final expenseCategories =
        categories.where((item) => item.type == 'expense').toList();

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.92,
        ),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Da ghi nhan: Chi phi',
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: 0.12),
                  child: const Icon(Icons.receipt_long_outlined),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    aiResult.merchantName ?? 'Hoa don',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
                Text(
                  CurrencyHelper.formatVnd(aiResult.totalAmount),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...aiResult.splitItems.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color:
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(16),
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
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<int>(
                        value: selectedCategoryIds[index],
                        decoration: const InputDecoration(
                          labelText: 'Danh muc',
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
                      if (selectedCategoryIds[index] == null) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Neu de trong, khi luu he thong se goi y tao moi hoac de Unknown.',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: isSaving ? null : onSave,
                icon: isSaving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check_rounded),
                label: Text(isSaving ? 'Dang luu...' : 'Xac nhan luu'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CreatedTransactionsBubble extends StatelessWidget {
  const _CreatedTransactionsBubble({
    required this.transactions,
  });

  final List<TransactionModel> transactions;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.94,
        ),
        child: Column(
          children: transactions
              .map(
                (transaction) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _CreatedTransactionCard(transaction: transaction),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class _CreatedTransactionCard extends StatelessWidget {
  const _CreatedTransactionCard({
    required this.transaction,
  });

  final TransactionModel transaction;

  @override
  Widget build(BuildContext context) {
    final color = transaction.categoryColor != null
        ? IconColorHelper.hexToColor(transaction.categoryColor)
        : Colors.blueGrey;
    final icon = IconColorHelper.stringToIconData(transaction.categoryIcon);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: color.withValues(alpha: 0.28),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 23,
            backgroundColor: color.withValues(alpha: 0.16),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  transaction.categoryName ?? 'Unknown',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  DateTimeHelper.formatTransactionDateTime(
                    transaction.transactionDate,
                  ),
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '-${CurrencyHelper.formatVnd(transaction.amount)}',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
          ),
        ],
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  const _InputBar({
    required this.controller,
    required this.isBusy,
    required this.onCamera,
    required this.onGallery,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool isBusy;
  final VoidCallback onCamera;
  final VoidCallback onGallery;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 14,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          children: [
            IconButton(
              onPressed: isBusy ? null : onCamera,
              icon: const Icon(Icons.camera_alt_outlined),
            ),
            IconButton(
              onPressed: isBusy ? null : onGallery,
              icon: const Icon(Icons.photo_library_outlined),
            ),
            Expanded(
              child: TextField(
                controller: controller,
                enabled: !isBusy,
                decoration: const InputDecoration(
                  hintText: 'Gui receipt de AI tach giao dich...',
                  border: InputBorder.none,
                ),
                onSubmitted: (_) => onSend(),
              ),
            ),
            FilledButton(
              onPressed: isBusy ? null : onSend,
              style: FilledButton.styleFrom(
                shape: const CircleBorder(),
                padding: const EdgeInsets.all(12),
              ),
              child: const Icon(Icons.send_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
