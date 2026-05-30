import 'dart:io';

import 'package:ai_money_assistant_app/features/transactions/data/models/transaction_model.dart';
import 'package:ai_money_assistant_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../../../core/utils/currency_helper.dart';
import '../../../../core/utils/date_time_helper.dart';
import '../../../../core/utils/icon_color_helper.dart';
import '../../../categories/data/models/category_model.dart';
import '../../../categories/presentation/providers/category_provider.dart';
import '../../../categories/presentation/widgets/category_form.dart';
import '../../../receipts/data/models/create_receipt_transaction_request.dart';
import '../../../receipts/data/models/create_split_transactions_request.dart';
import '../../../receipts/data/models/receipt_ai_result_model.dart';
import '../../../receipts/data/models/receipt_model.dart';
import '../../../receipts/presentation/providers/receipt_ai_settings_provider.dart';
import '../../../receipts/presentation/providers/receipt_provider.dart';

import '../../../voice/data/models/voice_input_model.dart';
import '../../../voice/data/models/create_voice_transaction_request.dart';
import '../../../voice/presentation/providers/voice_input_provider.dart';
import '../../../voice/presentation/providers/voice_confirm_provider.dart';
import '../../../voice/presentation/widgets/voice_result_card.dart';

import '../../data/assistant_chat_cache_service.dart';

class AiTransactionAssistantScreen extends ConsumerStatefulWidget {
  const AiTransactionAssistantScreen({super.key});

  @override
  ConsumerState<AiTransactionAssistantScreen> createState() =>
      _AiTransactionAssistantScreenState();
}

class _AiTransactionAssistantScreenState
    extends ConsumerState<AiTransactionAssistantScreen> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  final _picker = ImagePicker();

  final List<_AiMessage> _messages = [];
  final Map<int, int?> _selectedCategoryIds = {};
  final _cacheService = AssistantChatCacheService();
  bool _isAssistantBusy = false;


  @override
  void initState() {
    super.initState();


    // Future.microtask(() {
    //   ref.read(categoryProvider.notifier).fetchCategories();
    //   ref.read(receiptProvider.notifier).clear();
    //
    //   setState(() {
    //     _messages.add(
    //       _AiMessage.assistant(
    //         text:
    //         'Chào bạn! Mình có thể giúp bạn ghi chi tiêu bằng hóa đơn, giọng nói hoặc nhập text.',
    //       ),
    //     );
    //   });
    // });
    Future.microtask(() async {
      ref.read(categoryProvider.notifier).fetchCategories();
      ref.read(receiptProvider.notifier).clear();

      final cached = await _cacheService.load();

      if (!mounted) return;

      setState(() {
        if (cached.isNotEmpty) {
          _messages
            ..clear()
            ..addAll(cached.map(_AiMessage.fromCacheJson));
        } else {
          _messages.add(
            _AiMessage.assistant(
              text:
              'Chào bạn! Mình có thể giúp bạn ghi chi tiêu bằng hóa đơn, giọng nói hoặc nhập text.',
            ),
          );
        }
      });
      _saveChatCache();

      _scrollToBottom();
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 120), () {
      if (!_scrollController.hasClients) return;

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    });
  }

  Future<void> _saveChatCache() async {
    final cacheable = _messages
        .where((m) =>
    !m.isLoading &&
        m.receipt == null &&
        m.voiceInput == null)
        .map((m) => m.toCacheJson())
        .toList();

    await _cacheService.save(cacheable);
  }

  Future<void> _openSettings() async {
    final l10n = AppLocalizations.of(context)!;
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
                    // 'Cài đặt tạo giao dịch',
                    l10n.settingsTitle,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    value: settings.splitReceipt,
                    onChanged: notifier.setSplitReceipt,
                    title: Text(l10n.splitReceiptByCategory),  // Tách hoa đơn theo danh mục
                    subtitle: Text(
                      // 'Bật để AI tự tách hóa đơn thành nhiều giao dịch.',
                      l10n.splitReceiptByCategorySubtitle,
                    ),
                  ),
                  SwitchListTile(
                    value: settings.confirmBeforeSave,
                    onChanged: notifier.setConfirmBeforeSave,
                    title: Text(l10n.confirmBeforeSave),  // Xác nhận trước khi lưu), // Xác nhận trước khi lưu
                    subtitle: Text(
                      // 'Bật để xem lại kết quả AI trước khi tạo giao dịch.',
                      l10n.confirmBeforeSaveSubtitle,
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

  Future<void> _openReceiptPicker() async {
    final l10n = AppLocalizations.of(context)!;
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: Text(l10n.receiptCapture), // Chụp hóa đơn
                onTap: () {
                  Navigator.pop(context);
                  _scanReceipt(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: Text(l10n.selectFromGallery), // Chọn ảnh từ thư viện
                onTap: () {
                  Navigator.pop(context);
                  _scanReceipt(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _scanReceipt(ImageSource source) async {
    if (_isAssistantBusy) return;

    setState(() {
      _isAssistantBusy = true;
    });
    try{
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1600,
      );
      final l10n = AppLocalizations.of(context)!;

      if (picked == null) return;

      final settingsAtScanTime = ref.read(receiptAiSettingsProvider);
      final useSplitReceipt = settingsAtScanTime.splitReceipt;

      final confirmBeforeSave = settingsAtScanTime.confirmBeforeSave;

      setState(() {
        _messages.add(_AiMessage.userImage(imagePath: picked.path));
        _messages.add(
          _AiMessage.assistant(
            text: useSplitReceipt
                ? l10n.aiReadingReceiptSplit // Mình đang đọc hóa đơn và tách giao dịch theo danh mục...'
                : l10n.aiReadingReceipt, // 'Mình đang đọc hóa đơn và tạo một giao dịch...'
            isLoading: true,
          ),
        );
      });
      _saveChatCache();

      _scrollToBottom();
      _selectedCategoryIds.clear();

      if (useSplitReceipt) {
        await ref.read(receiptProvider.notifier).scanSplit(picked.path);
      } else {
        await ref.read(receiptProvider.notifier).scanSingle(picked.path);
      }

      if (!mounted) return;

      final receiptState = ref.read(receiptProvider);

      setState(() {
        _messages.removeWhere((m) => m.isLoading);
      });

      if (receiptState.errorMessage != null) {
        setState(() {
          _messages.add(_AiMessage.assistant(text: receiptState.errorMessage!));
        });
        _saveChatCache();
        _scrollToBottom();
        return;
      }

      final receipt = receiptState.scannedReceipt;
      final aiResult = receipt?.aiResult;

      if (receipt == null || aiResult == null) return;

      await _autoResolveCategories(
        aiResult,
        useSplitReceipt: useSplitReceipt,
      );

      final latestSettings = ref.read(receiptAiSettingsProvider);

      if (confirmBeforeSave) {
        setState(() {
          _messages.add(
            _AiMessage.receiptResult(
              receipt: receipt,
              useSplitReceipt: useSplitReceipt,
            ),
          );
        });
        _saveChatCache();
      } else {
        await _saveReceiptTransactions(
          receipt,
          useSplitReceipt: useSplitReceipt,
        );
      }

      _scrollToBottom();
    }finally{
      if(mounted){
        setState(() {
          _isAssistantBusy = false;
        });
      }
    }
  }

  List<ReceiptSplitItemModel> _receiptItemsForMode(
      ReceiptAiResultModel aiResult, {
        required bool useSplitReceipt,
      }) {
    if (useSplitReceipt && aiResult.splitItems.isNotEmpty) {
      return aiResult.splitItems;
    }

    final first = aiResult.splitItems.isNotEmpty ? aiResult.splitItems.first : null;

    final l10n = AppLocalizations.of(context)!;
    return [
      ReceiptSplitItemModel(
        amount: aiResult.totalAmount,
        suggestedType: 'expense',
        suggestedCategoryName: l10n.receipt, // Hóa đơn
        suggestedTitle: first?.suggestedTitle ??
            aiResult.merchantName ??
            l10n.expenseFromReceipt, // 'Chi tiêu từ hóa đơn'
        note: first?.note ?? l10n.createFromReceipt, // 'Tạo từ Receipt AI'
      ),
    ];
  }

  Future<void> _autoResolveCategories(
      ReceiptAiResultModel aiResult, {
        required bool useSplitReceipt,
      }) async {
    await ref.read(categoryProvider.notifier).fetchCategories();

    final items = _receiptItemsForMode(
      aiResult,
      useSplitReceipt: useSplitReceipt,
    );

    for (var i = 0; i < items.length; i++) {
      final item = items[i];

      final suggestedName =
      useSplitReceipt ? item.suggestedCategoryName : 'Hóa đơn'; // Hóa đơn

      var categories = ref.read(categoryProvider).categories;
      var match = _findExactCategory(categories, suggestedName);

      if (match != null) {
        _selectedCategoryIds[i] = match.id;
        continue;
      }

      final created = await _showCreateCategoryDialog(
        initialName: suggestedName,
        initialIcon: useSplitReceipt ? _suggestIcon(suggestedName) : 'receipt_long',
        initialColor: useSplitReceipt ? _suggestColor(i) : '#6366F1',
      );

      if (created != null) {
        _selectedCategoryIds[i] = created.id;
      } else {
        await ref.read(categoryProvider.notifier).fetchCategories();
        categories = ref.read(categoryProvider).categories;
        match = _findExactCategory(categories, suggestedName);
        _selectedCategoryIds[i] = match?.id;
      }
    }
  }

  CategoryModel? _findExactCategory(
      List<CategoryModel> categories,
      String name,
      { String type = 'expense'}
      ) {
    final normalized = _normalizeCategoryName(name);

    for (final category in categories) {
      if (category.type != type) continue;
      if (_normalizeCategoryName(category.name) == normalized) {
        return category;
      }
    }

    return null;
  }

  CategoryModel? _findCategory(
      List<CategoryModel> categories,
      String suggestedName,
      { String type = 'expense'}
      ) {
    final normalized = _normalizeCategoryName(suggestedName);

    for (final category in categories) {
      if (category.type != type) continue;

      final name = _normalizeCategoryName(category.name);

      if (name == normalized ||
          name.contains(normalized) ||
          normalized.contains(name)) {
        return category;
      }
    }

    return null;
  }

  Future<CategoryModel?> _showCreateCategoryDialog({
    required String initialName,
    required String initialIcon,
    required String initialColor,
    String type = 'expense'
  }) async {
    final l10n=AppLocalizations.of(context)!;
    return showModalBottomSheet<CategoryModel?>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: CategoryForm(
            initialName: initialName,
            initialType: type,
            initialIcon: initialIcon,
            initialColor: initialColor,
            submitText: l10n.createCategory,  //Tạo danh mục
            lockType: false, // cho user chọn thu nhập / chi tiêu
            onSubmit: ({
              required String name,
              required String type,
              String? icon,
              String? color,
            }) async {
              final finalName = name.trim();

              if (finalName.isEmpty) return;

              await ref.read(categoryProvider.notifier).fetchCategories();

              final existing = _findExactCategory(
                ref.read(categoryProvider).categories,
                finalName,
                type: type
              );

              if (existing != null) {
                if (context.mounted) {
                  Navigator.pop(context, existing);
                }
                return;
              }

              await ref.read(categoryProvider.notifier).createCategory(
                name: finalName,
                type: type,
                icon: icon ?? 'category',
                color: color ?? '#6366F1',
              );

              await ref.read(categoryProvider.notifier).fetchCategories();

              final created = _findExactCategory(
                ref.read(categoryProvider).categories,
                finalName,
                type: type
              );

              if (context.mounted) {
                Navigator.pop(context, created);
              }
            },
          ),
        );
      },
    );
  }

  Future<void> _saveReceiptTransactions(
      ReceiptModel receipt, {
        required bool useSplitReceipt,
      }) async {
    final aiResult = receipt.aiResult;
    if (aiResult == null) return;

    if (useSplitReceipt) {
      await _saveSplitTransactions(receipt, aiResult);
    } else {
      await _saveSingleTransaction(receipt, aiResult);
    }
  }

  Future<void> _saveSingleTransaction(ReceiptModel receipt, ReceiptAiResultModel aiResult,) async {
    final first = aiResult.splitItems.isNotEmpty ? aiResult.splitItems.first : null;

    final request = CreateReceiptTransactionRequest(
      receiptScanId: receipt.id,
      categoryId: _selectedCategoryIds[0],
      type: 'expense',
      amount: aiResult.totalAmount,
      title: first?.suggestedTitle ??
          aiResult.merchantName ??
          'Chi tiêu từ hóa đơn',
      note: first?.note ?? 'Tạo từ Receipt AI',
      transactionDate: _resolveReceiptTransactionDate(aiResult),
    );

    final success = await ref
        .read(receiptProvider.notifier)
        .createTransactionFromReceipt(request);

    if (success) {
      final createdTransaction = ref.read(receiptProvider).createdTransaction;

      _addCreatedTransactionCards(
        [
          _CreatedTransactionUi.fromReceiptItem(
            item: ReceiptSplitItemModel(
              amount: aiResult.totalAmount,
              suggestedType: 'expense',
              suggestedCategoryName: 'Hóa đơn',
              suggestedTitle: first?.suggestedTitle ??
                  aiResult.merchantName ??
                  'Chi tiêu từ hóa đơn',
              note: first?.note,
            ),
            category: _categoryById(_selectedCategoryIds[0]),
            transaction: createdTransaction,
          ),
        ],
        receiptId: receipt.id,
      );
    } else {
      _addErrorMessage();
    }
  }

  Future<void> _saveSplitTransactions(ReceiptModel receipt, ReceiptAiResultModel aiResult,) async {
    final transactionDate = _resolveReceiptTransactionDate(aiResult);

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

    final success =
    await ref.read(receiptProvider.notifier).createSplitTransactions(request);

    if (success) {
      final createdTransactions = ref.read(receiptProvider).createdTransactions;

      _addCreatedTransactionCards(
        aiResult.splitItems.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;

          final transaction =
          index < createdTransactions.length ? createdTransactions[index] : null;

          return _CreatedTransactionUi.fromReceiptItem(
            item: item,
            category: _categoryById(_selectedCategoryIds[index]),
            transaction: transaction,
          );
        }).toList(),
        receiptId: receipt.id,
      );

      _markReceiptMessageSaved(receipt.id);
    } else {
      _addErrorMessage();
    }
  }

  Future<void> _startVoice() async {
    if (_isAssistantBusy) return;

    setState(() {
      _isAssistantBusy = true;
    });

    try{
      final transcript = await showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (_) => const _VoiceComposerSheet(),
      );

      if (transcript == null || transcript.trim().isEmpty) return;

      final settingsAtStart = ref.read(receiptAiSettingsProvider);
      final confirmBeforeSave = settingsAtStart.confirmBeforeSave;

      setState(() {
        _messages.add(_AiMessage.user(text: transcript));
        _messages.add(
          _AiMessage.assistant(
            text: 'Mình đang phân tích giọng nói...',
            isLoading: true,
          ),
        );
      });
      _saveChatCache();

      _scrollToBottom();

      final notifier = ref.read(voiceInputProvider.notifier);

      notifier.setTranscript(transcript.trim());
      await notifier.parse();

      final voiceState = ref.read(voiceInputProvider);

      setState(() {
        _messages.removeWhere((m) => m.isLoading);
      });

      if (voiceState.errorMessage != null) {
        setState(() {
          _messages.add(_AiMessage.assistant(text: voiceState.errorMessage!));
        });
        _saveChatCache();
        _scrollToBottom();
        return;
      }

      final voiceInput = voiceState.voiceInput;
      if (voiceInput == null) return;

      final latestSettings = ref.read(receiptAiSettingsProvider);

      if (confirmBeforeSave) {
        setState(() {
          _messages.add(
            _AiMessage.voiceResult(
              voiceInput: voiceInput,
            ),
          );
        });
        _saveChatCache();
      } else {
        // final selectedCategoryId =
        // await _resolveVoiceCategoryLikeReceipt(voiceInput);
        //
        // await _autoSaveVoiceTransaction(
        //   voiceInput,
        //   categoryId: selectedCategoryId,
        // );
        await _autoSaveVoiceTransaction(voiceInput);
      }

      _scrollToBottom();
    }finally{
      if(mounted) {
        setState(() {
          _isAssistantBusy = false;
        });
      }
    }
  }

  Future<void> _autoSaveVoiceTransaction(VoiceInputModel voiceInput, {int? categoryId}) async {
    final ai = voiceInput.aiResult;
    if (ai == null) return;

    await ref.read(categoryProvider.notifier).fetchCategories();

    // final category = _findCategory(
    //   ref.read(categoryProvider).categories,
    //   ai.suggestedCategoryName,
    // );
    final type = ai.suggestedType == 'income' ? 'income' : 'expense';
    final category = categoryId != null
        ? _categoryById(categoryId)
        : _findCategory(
      ref.read(categoryProvider).categories,
      ai.suggestedCategoryName,
      type: type,
    );

    setState(() {
      _messages.add(
        _AiMessage.assistant(
          text: 'Đang lưu giao dịch từ giọng nói...',
          isLoading: true,
        ),
      );
    });
    _saveChatCache();

    final request = CreateVoiceTransactionRequest(
      voiceInputId: voiceInput.id,
      categoryId: categoryId ?? category?.id,
      type: ai.suggestedType,
      amount: ai.amount,
      title: ai.suggestedTitle,
      note: ai.note,
      transactionDate: _resolveVoiceTransactionDate(ai.transactionDate),
    );

    await ref.read(voiceConfirmProvider.notifier).save(request);

    final state = ref.read(voiceConfirmProvider);

    setState(() {
      _messages.removeWhere((m) => m.isLoading);
    });

    if (state.errorMessage != null) {
      setState(() {
        _messages.add(_AiMessage.assistant(text: state.errorMessage!));
      });
      return;
    }

    setState(() {
      _messages.add(
        _AiMessage.assistant(
          text: 'Mình đã lưu giao dịch cho bạn.',
        ),
      );

      _messages.add(
        _AiMessage.transaction(
          transaction: _CreatedTransactionUi(
            id: null,
            title: category?.name ?? 'Unknown',
            subtitle: ai.suggestedTitle,
            amountText: CurrencyHelper.formatVnd(ai.amount),
            color: category?.color != null
                ? IconColorHelper.hexToColor(category!.color)
                : Colors.grey,
            icon: category?.icon != null
                ? IconColorHelper.stringToIconData(category!.icon)
                : Icons.category_outlined,
            transaction: null,
            type: ai.suggestedType,
          ),
        ),
      );
    });
    _saveChatCache();
  }

  void _markReceiptMessageSaved(int receiptId) {
    setState(() {
      for (var i = 0; i < _messages.length; i++) {
        final msg = _messages[i];
        if (msg.receipt?.id == receiptId) {
          _messages[i] = msg.copyWith(isSaved: true);
          break;
        }
      }
    });
  }

  CategoryModel? _categoryById(int? id) {
    if (id == null) return null;

    final categories = ref.read(categoryProvider).categories;
    try {
      return categories.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  void _addCreatedTransactionCards(List<_CreatedTransactionUi> transactions, {int? receiptId,}) {
    final state = ref.read(receiptProvider);

    setState(() {
      if (receiptId != null) {
        _messages.removeWhere((message) => message.receipt?.id == receiptId);
      }

      _messages.add(
        _AiMessage.assistant(
          text: state.successMessage ?? 'Mình đã lưu giao dịch cho bạn.',
        ),
      );

      for (final transaction in transactions) {
        _messages.add(_AiMessage.transaction(transaction: transaction));
      }
    });
    _saveChatCache();
    _scrollToBottom();
  }

  void _addErrorMessage() {
    final state = ref.read(receiptProvider);

    setState(() {
      _messages.add(
        _AiMessage.assistant(
          text: state.errorMessage ?? 'Lưu giao dịch thất bại.',
        ),
      );
    });
    _saveChatCache();

    _scrollToBottom();
  }

  String _suggestIcon(String name) {
    final lower = name.toLowerCase();

    if (lower.contains('ăn') || lower.contains('food')) return 'restaurant';
    if (lower.contains('mua') || lower.contains('shopping')) {
      return 'shopping_bag';
    }
    if (lower.contains('di chuyển') || lower.contains('xe')) {
      return 'directions_car';
    }
    if (lower.contains('du lịch') || lower.contains('travel')) {
      return 'flight';
    }
    if (lower.contains('hóa đơn') || lower.contains('receipt')) {
      return 'receipt_long';
    }

    return 'category';
  }

  String _suggestColor(int index) {
    const colors = [
      '#FF6B6B',
      '#4D96FF',
      '#2ECC71',
      '#F59E0B',
      '#8B5CF6',
      '#EC4899',
    ];

    return colors[index % colors.length];
  }

  // void _sendText() {
  //   final text = _textController.text.trim();
  //   if (text.isEmpty) return;
  //
  //   _textController.clear();
  //
  //   setState(() {
  //     _messages.add(_AiMessage.user(text: text));
  //     _messages.add(
  //       _AiMessage.assistant(
  //         text:
  //         'cho cho text ',
  //       ),
  //     );
  //   });
  //
  //   _scrollToBottom();
  // }

  Future<int?> _resolveVoiceCategoryLikeReceipt(
      VoiceInputModel voiceInput,
      ) async {
    final ai = voiceInput.aiResult;
    if (ai == null) return null;

    final type = ai.suggestedType == 'income' ? 'income' : 'expense';

    final suggestedName = ai.suggestedCategoryName.trim().isNotEmpty
        ? ai.suggestedCategoryName.trim()
        : type == 'income'
        ? 'Thu nhập'
        : 'Danh mục mới';

    await ref.read(categoryProvider.notifier).fetchCategories();

    var categories = ref.read(categoryProvider).categories;
    var match = _findCategory(
      categories,
      suggestedName,
      type: type,
    );

    if (match != null) {
      return match.id;
    }

    final created = await _showCreateCategoryDialog(
      initialName: suggestedName,
      initialIcon: type == 'income' ? 'payments' : _suggestIcon(suggestedName),
      initialColor: type == 'income' ? '#2ECC71' : '#6366F1',
      type: type,
    );

    await ref.read(categoryProvider.notifier).fetchCategories();

    if (created != null) {
      return created.id;
    }

    categories = ref.read(categoryProvider).categories;
    match = _findExactCategory(
      categories,
      suggestedName,
      type: type,
    );

    return match?.id;
  }

  Future<void> _sendText() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    _textController.clear();

    final settingsAtStart = ref.read(receiptAiSettingsProvider);

    setState(() {
      _messages.add(_AiMessage.user(text: text));
      _messages.add(
        _AiMessage.assistant(
          text: 'Mình đang phân tích nội dung...',
          isLoading: true,
        ),
      );
    });
    _saveChatCache();

    _scrollToBottom();

    final notifier = ref.read(voiceInputProvider.notifier);

    notifier.setTranscript(text);
    await notifier.parse();

    final voiceState = ref.read(voiceInputProvider);

    setState(() {
      _messages.removeWhere((m) => m.isLoading);
    });

    if (voiceState.errorMessage != null) {
      setState(() {
        _messages.add(_AiMessage.assistant(text: voiceState.errorMessage!));
      });
      _saveChatCache();
      return;
    }

    final voiceInput = voiceState.voiceInput;
    if (voiceInput == null || voiceInput.aiResult == null) return;

    final selectedCategoryId =
    await _resolveVoiceCategoryLikeReceipt(voiceInput);

    _selectedCategoryIds[voiceInput.id] = selectedCategoryId;

    if (settingsAtStart.confirmBeforeSave) {
      setState(() {
        _messages.add(
          _AiMessage.voiceResult(
            voiceInput: voiceInput,
          ),
        );
      });
      _saveChatCache();
    } else {
      await _autoSaveVoiceTransaction(
        voiceInput,
        categoryId: selectedCategoryId,
      );
    }

    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final receiptState = ref.watch(receiptProvider);
    final categories = ref.watch(categoryProvider).categories;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            _Header(
              onBack: () => Navigator.pop(context, true),
              onSettings: _openSettings,
            ),
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final message = _messages[index];

                  if (message.receipt != null) {
                    return _ReceiptResultCard(
                      receipt: message.receipt!,
                      categories: categories,
                      selectedCategoryIds: _selectedCategoryIds,
                      isSaving: receiptState.isSaving,
                      isSaved: message.isSaved,
                      useSplitReceipt: message.useSplitReceipt ?? true,
                      receiptItems: _receiptItemsForMode(
                        message.receipt!.aiResult!,
                        useSplitReceipt: message.useSplitReceipt ?? true,
                      ),
                      onCategoryChanged: (itemIndex, categoryId) {
                        setState(() {
                          _selectedCategoryIds[itemIndex] = categoryId;
                        });
                      },
                      onCreateCategory: (itemIndex, suggestedName) async {
                        final created = await _showCreateCategoryDialog(
                          initialName: suggestedName.isNotEmpty
                              ? suggestedName
                              : 'Danh mục mới',
                          initialIcon: _suggestIcon(suggestedName),
                          initialColor: _suggestColor(itemIndex),
                        );

                        if (created != null) {
                          setState(() {
                            _selectedCategoryIds[itemIndex] = created.id;
                          });
                        }
                      },
                      onSave: () => _saveReceiptTransactions(
                        message.receipt!,
                        useSplitReceipt: message.useSplitReceipt ?? true,
                      ),
                    );
                  }

                  if (message.transaction != null) {
                    return _TransactionChatCard(
                      transaction: message.transaction!,
                      onTap: () {
                        final transaction = message.transaction!.transaction;

                        if (transaction == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content:
                              Text('Không mở được giao dịch này để chỉnh sửa'),
                            ),
                          );
                          return;
                        }

                        context.push(
                          '/transactions/edit',
                          extra: transaction,
                        );
                      },
                    );
                  }

                  if (message.voiceInput != null) {
                    return _VoiceInlineResultCard(
                      voiceInput: message.voiceInput!,
                      categories: categories,
                      onCreateCategory: (suggestedName) async {
                        final created = await _showCreateCategoryDialog(
                          initialName: suggestedName.isNotEmpty ? suggestedName : 'Danh mục mới',
                          initialIcon: _suggestIcon(suggestedName),
                          initialColor: '#6366F1',
                        );

                        if (created != null) {
                          await ref.read(categoryProvider.notifier).fetchCategories();
                        }
                      },
                      onSaved: (transactionUi) {
                        setState(() {
                          _messages.removeWhere(
                                (m) => m.voiceInput?.id == message.voiceInput!.id,
                          );

                          _messages.add(
                            _AiMessage.assistant(
                              text: 'Mình đã lưu giao dịch từ giọng nói cho bạn.',
                            ),
                          );

                          _messages.add(_AiMessage.transaction(transaction: transactionUi));
                        });
                        _saveChatCache();

                        _scrollToBottom();
                      },
                    );
                  }

                  return _ChatBubble(message: message);
                },
              ),
            ),
            _QuickActions(
              onReceipt: _openReceiptPicker,
              onVoice: _startVoice,
            ),
            _InputBar(
              controller: _textController,
              isBusy: receiptState.isScanning || receiptState.isSaving || _isAssistantBusy,
              onCamera: _openReceiptPicker,
              onMic: _startVoice,
              onSend: _sendText,
            ),
          ],
        ),
      ),
    );
  }

  String _resolveReceiptTransactionDate(ReceiptAiResultModel aiResult) {
    final raw = aiResult.transactionDate;

    if (raw != null && raw.trim().isNotEmpty) {
      final normalized = raw.trim().replaceFirst(' ', 'T');
      final parsed = DateTime.tryParse(normalized);

      if (parsed != null) {
        return DateTimeHelper.toBackendDateTime(parsed);
      }
    }

    return DateTimeHelper.toBackendDateTime(DateTime.now());
  }
  String _resolveVoiceTransactionDate(String? raw) {
    if (raw != null && raw.trim().isNotEmpty) {
      final normalized = raw.trim().replaceFirst(' ', 'T');
      final parsed = DateTime.tryParse(normalized);

      if (parsed != null) {
        return DateTimeHelper.toBackendDateTime(parsed);
      }
    }

    return DateTimeHelper.toBackendDateTime(DateTime.now());
  }

  String _normalizeCategoryName(String value) {
    return value.toLowerCase().trim().replaceAll(RegExp(r'\s+'), ' ');
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.onBack,
    required this.onSettings,
  });

  final VoidCallback onBack;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.close_rounded),
          ),
          CircleAvatar(
            backgroundColor: Theme.of(context).colorScheme.primary,
            child: const Icon(
              Icons.savings_rounded,
              color: Colors.amberAccent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              // 'AI Transaction Assistant',
              l10n.aiAssistantTitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          IconButton(
            onPressed: onSettings,
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.onReceipt,
    required this.onVoice,
  });

  final VoidCallback onReceipt;
  final VoidCallback onVoice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context )!;
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          OutlinedButton.icon(
            onPressed: onReceipt,
            icon: const Icon(Icons.receipt_long_outlined, size: 18),
            label: Text(l10n.scanReceipt),  // Quét hóa đơn
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: onVoice,
            icon: const Icon(Icons.mic_none_rounded, size: 18),
            label: Text(l10n.voiceInput), // Nhập giọng nói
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
    required this.onMic,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool isBusy;
  final VoidCallback onCamera;
  final VoidCallback onMic;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 6, 12, 10),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            IconButton(
              onPressed: isBusy ? null : onCamera,
              icon: const Icon(Icons.camera_alt_outlined),
            ),
            Expanded(
              child: TextField(
                controller: controller,
                enabled: !isBusy,
                decoration: InputDecoration(
                  hintText: l10n.inputHint, //  'VD: bữa tối 100k, mua sắm 400k'
                  border: InputBorder.none,
                ),
                onSubmitted: (_) => onSend(),
              ),
            ),
            IconButton(
              onPressed: isBusy ? null : onMic,
              icon: const Icon(Icons.mic_none_rounded),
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

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({
    required this.message,
  });

  final _AiMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final l10n = AppLocalizations.of(context)!;

    if (message.imagePath != null) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(18).copyWith(
              bottomRight: const Radius.circular(4),
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.file(
              File(message.imagePath!),
              width: 150,
              height: 190,
              fit: BoxFit.cover,
            ),
          ),
        ),
      );
    }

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
            bottomRight: isUser ? const Radius.circular(4) : null,
            bottomLeft: isUser ? null : const Radius.circular(4),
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
            Flexible(child: Text(message.text ?? l10n.processing)), // 'Đang xử lý...'
          ],
        )
            : Text(message.text ?? ''),
      ),
    );
  }
}

class _ReceiptResultCard extends StatelessWidget {
  const _ReceiptResultCard({
    required this.receipt,
    required this.categories,
    required this.selectedCategoryIds,
    required this.isSaving,
    required this.isSaved,
    required this.useSplitReceipt,
    required this.receiptItems,
    required this.onCategoryChanged,
    required this.onSave,
    required this.onCreateCategory,
  });

  final ReceiptModel receipt;
  final List<CategoryModel> categories;
  final Map<int, int?> selectedCategoryIds;
  final bool isSaving;
  final bool isSaved;
  final bool useSplitReceipt;
  final List<ReceiptSplitItemModel> receiptItems;
  final void Function(int index, int? categoryId) onCategoryChanged;
  final VoidCallback onSave;
  final void Function(int index, String suggestedName) onCreateCategory;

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
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              aiResult.merchantName ?? 'Hóa đơn',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Tổng: ${CurrencyHelper.formatVnd(aiResult.totalAmount)}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            ...receiptItems.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;

              final suggestedName =
              useSplitReceipt ? item.suggestedCategoryName : 'Hóa đơn';

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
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
                    Text(item.note ?? suggestedName),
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
                        labelText: 'Danh mục',
                      ),
                      items: expenseCategories.map((category) {
                        return DropdownMenuItem<int>(
                          value: category.id,
                          child: Text(category.name),
                        );
                      }).toList(),
                      onChanged: isSaved
                          ? null
                          : (value) => onCategoryChanged(index, value),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: isSaved
                            ? null
                            : () => onCreateCategory(index, suggestedName),
                        icon: const Icon(Icons.add_circle_outline, size: 18),
                        label: const Text('Tạo danh mục mới'),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: (isSaving || isSaved) ? null : onSave,
                icon: isSaving
                    ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Icon(Icons.check_rounded),
                label: Text(
                  isSaving
                      ? 'Đang lưu...'
                      : isSaved
                      ? 'Đã lưu'
                      : 'Xác nhận lưu',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TransactionChatCard extends StatelessWidget {
  const _TransactionChatCard({
    required this.transaction,
    required this.onTap,
  });

  final VoidCallback onTap;
  final _CreatedTransactionUi transaction;

  @override
  Widget build(BuildContext context) {
    final color = transaction.color;
    final isIncome = transaction.type == 'income';

    return Align(
      alignment: Alignment.centerLeft,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: color.withValues(alpha: 0.35),
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.10),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withValues(alpha: 0.14),
                child: Icon(transaction.icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isIncome ? "Đã ghi nhận: Thu nhập" : "Đã ghi nhận: Chi tiêu",
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      transaction.title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      transaction.subtitle,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Text(
                transaction.amountText,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AiMessage {
  final String? text;
  final bool isUser;
  final bool isLoading;
  final String? imagePath;
  final ReceiptModel? receipt;
  final _CreatedTransactionUi? transaction;
  final bool isSaved;
  final bool? useSplitReceipt;
  final VoiceInputModel? voiceInput;

  const _AiMessage({
    this.text,
    required this.isUser,
    this.isLoading = false,
    this.imagePath,
    this.receipt,
    this.transaction,
    this.isSaved = false,
    this.useSplitReceipt,
    this.voiceInput,
  });

  factory _AiMessage.user({
    required String text,
  }) {
    return _AiMessage(text: text, isUser: true);
  }

  factory _AiMessage.userImage({
    required String imagePath,
  }) {
    return _AiMessage(
      isUser: true,
      imagePath: imagePath,
    );
  }

  factory _AiMessage.assistant({
    required String text,
    bool isLoading = false,
  }) {
    return _AiMessage(
      text: text,
      isUser: false,
      isLoading: isLoading,
    );
  }

  factory _AiMessage.receiptResult({
    required ReceiptModel receipt,
    required bool useSplitReceipt,
  }) {
    return _AiMessage(
      isUser: false,
      receipt: receipt,
      isSaved: false,
      useSplitReceipt: useSplitReceipt,
    );
  }

  factory _AiMessage.transaction({
    required _CreatedTransactionUi transaction,
  }) {
    return _AiMessage(
      isUser: false,
      transaction: transaction,
    );
  }

  factory _AiMessage.voiceResult({required VoiceInputModel voiceInput,}) {
    return _AiMessage(
      isUser: false,
      voiceInput: voiceInput,
    );
  }

  _AiMessage copyWith({
    String? text,
    bool? isUser,
    bool? isLoading,
    String? imagePath,
    ReceiptModel? receipt,
    _CreatedTransactionUi? transaction,
    bool? isSaved,
    bool? useSplitReceipt,
    VoiceInputModel? voiceInput,
  }) {
    return _AiMessage(
      text: text ?? this.text,
      isUser: isUser ?? this.isUser,
      isLoading: isLoading ?? this.isLoading,
      imagePath: imagePath ?? this.imagePath,
      receipt: receipt ?? this.receipt,
      transaction: transaction ?? this.transaction,
      isSaved: isSaved ?? this.isSaved,
      useSplitReceipt: useSplitReceipt ?? this.useSplitReceipt,
      voiceInput: voiceInput ?? this.voiceInput,
    );
  }
  Map<String, dynamic> toCacheJson() {
    return {
      'text': text,
      'isUser': isUser,
      'isLoading': false,
      'imagePath': imagePath,
      'isSaved': isSaved,
      'transaction': transaction?.toCacheJson(),
      'createdAt': DateTime.now().toIso8601String(),
    };
  }

  factory _AiMessage.fromCacheJson(Map<String, dynamic> json) {
    final transactionJson = json['transaction'];

    return _AiMessage(
      text: json['text']?.toString(),
      isUser: json['isUser'] == true,
      imagePath: json['imagePath']?.toString(),
      isSaved: json['isSaved'] == true,
      transaction: transactionJson is Map
          ? _CreatedTransactionUi.fromCacheJson(
        Map<String, dynamic>.from(transactionJson),
      )
          : null,
    );
  }

}

class _CreatedTransactionUi {
  final int? id;
  final String title;
  final String subtitle;
  final String amountText;
  final Color color;
  final IconData icon;
  final TransactionModel? transaction;
  final String type;

  const _CreatedTransactionUi({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amountText,
    required this.color,
    required this.icon,
    required this.transaction,
    required this.type,
  });

  factory _CreatedTransactionUi.fromReceiptItem({
    required ReceiptSplitItemModel item,
    required CategoryModel? category,
    int? id,
    required TransactionModel? transaction,
  }) {
    final color = category?.color != null
        ? IconColorHelper.hexToColor(category!.color)
        : Colors.grey;

    final icon = category?.icon != null
        ? IconColorHelper.stringToIconData(category!.icon)
        : Icons.category_outlined;

    return _CreatedTransactionUi(
      transaction: transaction,
      id: id,
      title: category?.name ?? 'Unknown',
      subtitle: item.suggestedTitle,
      amountText: CurrencyHelper.formatVnd(item.amount),
      color: color,
      icon: icon,
      type: category?.type ?? 'expense',
    );
  }
  Map<String, dynamic> toCacheJson() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'amountText': amountText,
      'color': '#${color.value.toRadixString(16).padLeft(8, '0')}',
      'iconCodePoint': icon.codePoint,
      'iconFontFamily': icon.fontFamily,
    };
  }

  factory _CreatedTransactionUi.fromCacheJson(Map<String, dynamic> json) {
    final colorRaw = json['color']?.toString() ?? '#ff9e9e9e';
    final hex = colorRaw.replaceAll('#', '');
    final colorValue = int.tryParse(hex, radix: 16) ?? 0xff9e9e9e;

    return _CreatedTransactionUi(
      id: json['id'] is int ? json['id'] as int : null,
      title: json['title']?.toString() ?? 'Unknown',
      subtitle: json['subtitle']?.toString() ?? '',
      amountText: json['amountText']?.toString() ?? '',
      color: Color(colorValue),
      icon: IconData(
        json['iconCodePoint'] is int
            ? json['iconCodePoint'] as int
            : Icons.category_outlined.codePoint,
        fontFamily: json['iconFontFamily']?.toString(),
      ),
      transaction: null,
      type: json['type']?.toString() ?? 'expense',
    );
  }
}

class _VoiceComposerSheet extends StatefulWidget {
  const _VoiceComposerSheet();

  @override
  State<_VoiceComposerSheet> createState() => _VoiceComposerSheetState();
}

class _VoiceComposerSheetState extends State<_VoiceComposerSheet> {
  final SpeechToText _speech = SpeechToText();
  final TextEditingController _controller = TextEditingController();

  bool _isListening = false;
  bool _isReady = false;
  bool _isInitializing = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initSpeech();
  }

  @override
  void dispose() {
    _speech.stop();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _initSpeech() async {
    setState(() {
      _isInitializing = true;
      _errorMessage = null;
    });

    try {
      final ok = await _speech.initialize(
        onStatus: (status) {
          debugPrint('STT status: $status');

          if (!mounted) return;

          if (status == 'notListening' || status == 'done') {
            setState(() {
              _isListening = false;
            });
          }
        },
        onError: (error) {
          debugPrint('STT error: ${error.errorMsg}');

          if (!mounted) return;

          setState(() {
            _isListening = false;
            _errorMessage = error.errorMsg;
          });
        },
      );

      if (!mounted) return;

      setState(() {
        _isReady = ok;
        _isInitializing = false;
        _errorMessage = ok
            ? null
            : 'Không khởi tạo được nhận diện giọng nói. Hãy kiểm tra quyền Microphone/Speech.';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isReady = false;
        _isInitializing = false;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _toggle() async {
    if (_isListening) {
      await _speech.stop();

      if (!mounted) return;
      setState(() {
        _isListening = false;
      });
      return;
    }

    if (!_isReady) {
      await _initSpeech();

      if (!_isReady) return;
    }

    setState(() {
      _isListening = true;
      _errorMessage = null;
    });

    await _speech.listen(
      localeId: 'vi_VN',
      listenMode: ListenMode.dictation,
      partialResults: true,
      cancelOnError: false,
      listenFor: const Duration(seconds: 60),
      pauseFor: const Duration(seconds: 4),
      onResult: (result) {
        debugPrint('STT words: ${result.recognizedWords}');

        if (!mounted) return;

        setState(() {
          _controller.text = result.recognizedWords;
          _controller.selection = TextSelection.collapsed(
            offset: _controller.text.length,
          );
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final canSubmit = _controller.text.trim().isNotEmpty;

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Nhập bằng giọng nói',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),

          if (_isInitializing)
            const Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            )
          else ...[
            TextField(
              controller: _controller,
              minLines: 3,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'Transcript',
                hintText: 'VD: Hôm nay tôi ăn trưa hết 50 nghìn',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),

            if (_errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ],

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _toggle,
                    icon: Icon(
                      _isListening
                          ? Icons.stop_circle_outlined
                          : Icons.mic_none_rounded,
                    ),
                    label: Text(_isListening ? 'Dừng' : 'Nói'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: canSubmit
                        ? () => Navigator.pop(
                      context,
                      _controller.text.trim(),
                    )
                        : null,
                    icon: const Icon(Icons.auto_awesome),
                    label: const Text('Phân tích'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Text(
              _isListening
                  ? 'Đang nghe... hãy nói rõ nội dung giao dịch'
                  : _isReady
                  ? 'Sẵn sàng ghi âm'
                  : 'Chưa sẵn sàng',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

class _VoiceInlineResultCard extends ConsumerStatefulWidget {
  const _VoiceInlineResultCard({
    required this.voiceInput,
    required this.categories,
    required this.onCreateCategory,
    required this.onSaved,
  });

  final VoiceInputModel voiceInput;
  final List<CategoryModel> categories;
  final Future<void> Function(String suggestedName) onCreateCategory;
  final void Function(_CreatedTransactionUi transactionUi) onSaved;

  @override
  ConsumerState<_VoiceInlineResultCard> createState() =>
      _VoiceInlineResultCardState();
}

class _VoiceInlineResultCardState
    extends ConsumerState<_VoiceInlineResultCard> {
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;

  int? _selectedCategoryId;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();

    final ai = widget.voiceInput.aiResult!;

    _titleController = TextEditingController(text: ai.suggestedTitle);
    _amountController = TextEditingController(text: ai.amount.toString());
    _noteController = TextEditingController(text: ai.note ?? '');

    // final match = _findCategory(widget.categories, ai.suggestedCategoryName);
    final type = ai.suggestedType == 'income' ? 'income' : 'expense';

    final match = _findCategory(
      widget.categories,
      ai.suggestedCategoryName,
      type: type,
    );
    _selectedCategoryId = match?.id;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  CategoryModel? _findCategory(
      List<CategoryModel> categories,
      String suggestedName,
      { String type = 'expense'}
      ) {
    final normalized = suggestedName.toLowerCase().trim();

    for (final category in categories) {
      if (category.type != 'expense') continue;

      final name = category.name.toLowerCase().trim();

      if (name == normalized ||
          name.contains(normalized) ||
          normalized.contains(name)) {
        return category;
      }
    }

    return null;
  }

  CategoryModel? _categoryById(int? id) {
    if (id == null) return null;

    try {
      return widget.categories.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  String _resolveTransactionDate() {
    final raw = widget.voiceInput.aiResult?.transactionDate;

    if (raw != null && raw.trim().isNotEmpty) {
      final normalized = raw.trim().replaceFirst(' ', 'T');
      final parsed = DateTime.tryParse(normalized);

      if (parsed != null) {
        return DateTimeHelper.toBackendDateTime(parsed);
      }
    }

    return DateTimeHelper.toBackendDateTime(DateTime.now());
  }

  Future<void> _save() async {
    final ai = widget.voiceInput.aiResult;
    if (ai == null) return;

    final amount = double.tryParse(_amountController.text.trim());

    if (amount == null || amount <= 0) {
      setState(() {
        _error = 'Số tiền không hợp lệ';
      });
      return;
    }

    if (_titleController.text.trim().isEmpty) {
      setState(() {
        _error = 'Tiêu đề không được để trống';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });

    final request = CreateVoiceTransactionRequest(
      voiceInputId: widget.voiceInput.id,
      categoryId: _selectedCategoryId,
      type: ai.suggestedType,
      amount: amount,
      title: _titleController.text.trim(),
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
      transactionDate: _resolveTransactionDate(),
    );

    await ref.read(voiceConfirmProvider.notifier).save(request);

    final state = ref.read(voiceConfirmProvider);

    if (!mounted) return;

    if (state.errorMessage != null) {
      setState(() {
        _isSaving = false;
        _error = state.errorMessage;
      });
      return;
    }

    final category = _categoryById(_selectedCategoryId);

    widget.onSaved(
      _CreatedTransactionUi(
        id: null,
        title: category?.name ?? 'Unknown',
        subtitle: _titleController.text.trim(),
        amountText: CurrencyHelper.formatVnd(amount),
        color: category?.color != null
            ? IconColorHelper.hexToColor(category!.color)
            : Colors.grey,
        icon: category?.icon != null
            ? IconColorHelper.stringToIconData(category!.icon)
            : Icons.category_outlined,
        transaction: null,
        type: ai.suggestedType == 'income' ? 'income' : 'expense',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ai = widget.voiceInput.aiResult;
    if (ai == null) return const SizedBox.shrink();

    final type = ai.suggestedType == 'income' ? 'income' : 'expense';

    final filteredCategories =
    widget.categories.where((item) => item.type == type).toList();

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Xác nhận giao dịch từ giọng nói',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(widget.voiceInput.transcript ?? ''),
            const SizedBox(height: 12),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Tiêu đề'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _amountController,
              decoration: const InputDecoration(labelText: 'Số tiền'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<int>(
              value: _selectedCategoryId,
              decoration: const InputDecoration(labelText: 'Danh mục'),
              items: filteredCategories.map((category) {
                return DropdownMenuItem<int>(
                  value: category.id,
                  child: Text(category.name),
                );
              }).toList(),
              onChanged: _isSaving
                  ? null
                  : (value) {
                setState(() {
                  _selectedCategoryId = value;
                });
              },
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _isSaving
                    ? null
                    : () async {
                  await widget.onCreateCategory(
                    ai.suggestedCategoryName,
                  );

                  if (!mounted) return;

                  final refreshedCategories =
                      ref.read(categoryProvider).categories;
                  final created = _findCategory(
                    refreshedCategories,
                    ai.suggestedCategoryName,
                  );

                  setState(() {
                    _selectedCategoryId = created?.id;
                  });
                },
                icon: const Icon(Icons.add_circle_outline, size: 18),
                label: const Text('Tạo danh mục mới'),
              ),
            ),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(labelText: 'Ghi chú'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Icon(Icons.check_rounded),
                label: Text(_isSaving ? 'Đang lưu...' : 'Xác nhận lưu'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}