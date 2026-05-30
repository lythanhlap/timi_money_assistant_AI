import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/currency_helper.dart';
import '../../../../core/utils/date_time_helper.dart';
import '../../../../core/utils/icon_color_helper.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../categories/data/models/category_model.dart';
import '../../../categories/presentation/providers/category_provider.dart';
import '../../../categories/presentation/widgets/category_form.dart';
import '../../data/models/create_voice_transaction_request.dart';
import '../../data/models/voice_ai_result_model.dart';
import '../../data/models/voice_input_model.dart';
import '../providers/voice_confirm_provider.dart';

class VoiceConfirmScreen extends ConsumerStatefulWidget {
  final VoiceInputModel voiceInput;

  const VoiceConfirmScreen({
    super.key,
    required this.voiceInput,
  });

  @override
  ConsumerState<VoiceConfirmScreen> createState() => _VoiceConfirmScreenState();
}

class _VoiceConfirmScreenState extends ConsumerState<VoiceConfirmScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late final TextEditingController _dateController;

  String _type = 'expense';
  int? _categoryId;

  @override
  void initState() {
    super.initState();

    final ai = widget.voiceInput.aiResult;
    _type = ai?.suggestedType == 'income' ? 'income' : 'expense';

    _titleController = TextEditingController(text: ai?.suggestedTitle ?? '');
    _amountController = TextEditingController(
      text: _formatAmountInput(ai?.amount ?? 0),
    );
    _noteController = TextEditingController(text: ai?.note ?? '');
    _dateController = TextEditingController(
      text: _resolveTransactionDate(ai),
    );

    Future.microtask(() async {
      ref.read(voiceConfirmProvider.notifier).reset();
      await ref.read(categoryProvider.notifier).fetchCategories();
      _autoMapCategory();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  void _autoMapCategory() {
    final ai = widget.voiceInput.aiResult;
    if (ai == null) return;

    final match = _findCategory(
      ref.read(categoryProvider).categories,
      ai.suggestedCategoryName,
      _type,
    );

    if (!mounted) return;
    setState(() => _categoryId = match?.id);
  }

  CategoryModel? _findCategory(
    List<CategoryModel> categories,
    String name,
    String type,
  ) {
    final normalized = _normalize(name);

    for (final category in categories) {
      if (category.type != type) continue;
      final categoryName = _normalize(category.name);
      if (categoryName == normalized ||
          categoryName.contains(normalized) ||
          normalized.contains(categoryName)) {
        return category;
      }
    }

    return null;
  }

  CategoryModel? _findExactCategory(
    List<CategoryModel> categories,
    String name,
    String type,
  ) {
    final normalized = _normalize(name);

    for (final category in categories) {
      if (category.type != type) continue;
      if (_normalize(category.name) == normalized) return category;
    }

    return null;
  }

  Future<void> _openCreateCategory() async {
    final ai = widget.voiceInput.aiResult;
    final initialName = ai?.suggestedCategoryName ?? 'Danh mục mới';

    final created = await showModalBottomSheet<CategoryModel?>(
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
            initialType: _type,
            initialIcon: _suggestIcon(initialName),
            initialColor: _type == 'income' ? '#2ECC71' : '#6366F1',
            submitText: 'Tạo danh mục',
            lockType: true,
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
                _type,
              );

              if (existing != null) {
                if (context.mounted) Navigator.pop(context, existing);
                return;
              }

              await ref.read(categoryProvider.notifier).createCategory(
                    name: finalName,
                    type: _type,
                    icon: icon ?? 'category',
                    color: color ?? (_type == 'income' ? '#2ECC71' : '#6366F1'),
                  );

              await ref.read(categoryProvider.notifier).fetchCategories();

              final created = _findExactCategory(
                ref.read(categoryProvider).categories,
                finalName,
                _type,
              );

              if (context.mounted) Navigator.pop(context, created);
            },
          ),
        );
      },
    );

    if (created != null && mounted) {
      setState(() => _categoryId = created.id);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final request = CreateVoiceTransactionRequest(
      voiceInputId: widget.voiceInput.id,
      categoryId: _categoryId,
      type: _type,
      amount: double.tryParse(_amountController.text.trim()) ?? 0,
      title: _titleController.text.trim(),
      note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
      transactionDate: _dateController.text.trim(),
    );

    final transaction = await ref.read(voiceConfirmProvider.notifier).save(request);
    if (!mounted || transaction == null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã lưu giao dịch từ giọng nói')),
    );
    context.pop(transaction);
  }

  @override
  Widget build(BuildContext context) {
    final confirmState = ref.watch(voiceConfirmProvider);
    final categories = ref.watch(categoryProvider).categories;
    final ai = widget.voiceInput.aiResult;
    final filteredCategories = categories.where((item) => item.type == _type).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Xác nhận giao dịch')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.voiceInput.transcript ?? '',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    if (ai != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        CurrencyHelper.formatVnd(ai.amount),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _type,
                decoration: const InputDecoration(labelText: 'Loại giao dịch'),
                items: const [
                  DropdownMenuItem(value: 'expense', child: Text('Chi tiêu')),
                  DropdownMenuItem(value: 'income', child: Text('Thu nhập')),
                ],
                onChanged: confirmState.isSaving
                    ? null
                    : (value) {
                        if (value == null) return;
                        setState(() {
                          _type = value;
                          _categoryId = null;
                        });
                        _autoMapCategory();
                      },
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _titleController,
                label: 'Tiêu đề',
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Vui lòng nhập tiêu đề'
                    : null,
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _amountController,
                label: 'Số tiền',
                keyboardType: TextInputType.number,
                validator: (value) {
                  final amount = double.tryParse(value?.trim() ?? '');
                  if (amount == null || amount <= 0) return 'Số tiền không hợp lệ';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                value: _categoryId,
                decoration: const InputDecoration(labelText: 'Danh mục'),
                items: filteredCategories.map((category) {
                  return DropdownMenuItem<int>(
                    value: category.id,
                    child: Row(
                      children: [
                        Icon(
                          IconColorHelper.stringToIconData(category.icon),
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(category.name),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: confirmState.isSaving
                    ? null
                    : (value) => setState(() => _categoryId = value),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: confirmState.isSaving ? null : _openCreateCategory,
                  icon: const Icon(Icons.add_circle_outline, size: 18),
                  label: const Text('Tạo danh mục mới'),
                ),
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _dateController,
                label: 'Ngày giao dịch',
                hintText: 'YYYY-MM-DD HH:mm:ss',
                validator: (value) => value == null || DateTime.tryParse(value.replaceFirst(' ', 'T')) == null
                    ? 'Ngày không hợp lệ'
                    : null,
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _noteController,
                label: 'Ghi chú',
              ),
              if (confirmState.errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  confirmState.errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 20),
              AppButton(
                text: confirmState.isSaved ? 'Đã lưu' : 'Lưu giao dịch',
                icon: Icons.check_rounded,
                isLoading: confirmState.isSaving,
                onPressed: confirmState.isSaving || confirmState.isSaved ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _resolveTransactionDate(VoiceAiResultModel? ai) {
    final raw = ai?.transactionDate;
    if (raw != null && raw.trim().isNotEmpty) {
      final normalized = raw.trim().replaceFirst(' ', 'T');
      final parsed = DateTime.tryParse(normalized);
      if (parsed != null) return DateTimeHelper.toBackendDateTime(parsed);
    }
    return DateTimeHelper.toBackendDateTime(DateTime.now());
  }

  String _formatAmountInput(double value) {
    if (value.truncateToDouble() == value) return value.toInt().toString();
    return value.toString();
  }

  String _normalize(String value) {
    return value.toLowerCase().trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  String _suggestIcon(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('ăn') || lower.contains('food')) return 'restaurant';
    if (lower.contains('cafe') || lower.contains('cà phê')) return 'local_cafe';
    if (lower.contains('mua') || lower.contains('shopping')) return 'shopping_bag';
    if (lower.contains('xe') || lower.contains('grab') || lower.contains('di chuyển')) return 'directions_car';
    if (lower.contains('lương') || lower.contains('thu nhập')) return 'payments';
    return 'category';
  }
}
