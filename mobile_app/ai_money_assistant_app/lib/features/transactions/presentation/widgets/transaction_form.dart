import 'package:flutter/material.dart';

import '../../../../core/utils/validators.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../categories/data/models/category_model.dart';
import '../../../../core/utils/date_time_helper.dart';


class TransactionForm extends StatefulWidget {
  const TransactionForm({
    super.key,
    required this.categories,
    required this.onSubmit,
    required this.isSaving,
    this.initialType = 'expense',
    this.initialCategoryId,
    this.initialAmount,
    this.initialTitle,
    this.initialNote,
    this.initialTransactionDate,
    this.submitText = 'Lưu',
  });

  final List<CategoryModel> categories;
  final Future<void> Function({
  required String type,
  required int? categoryId,
  required double amount,
  required String title,
  String? note,
  required DateTime transactionDate,
  }) onSubmit;
  final bool isSaving;

  final String initialType;
  final int? initialCategoryId;
  final double? initialAmount;
  final String? initialTitle;
  final String? initialNote;
  final DateTime? initialTransactionDate;
  final String submitText;

  @override
  State<TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends State<TransactionForm> {
  final _formKey = GlobalKey<FormState>();

  late String _selectedType;
  int? _selectedCategoryId;
  late DateTime _selectedDateTime;

  late final TextEditingController _amountController;
  late final TextEditingController _titleController;
  late final TextEditingController _noteController;

  List<CategoryModel> get _filteredCategories {
    return widget.categories
        .where((item) => item.type == _selectedType)
        .toList();
  }

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType;
    _selectedCategoryId = widget.initialCategoryId;
    _selectedDateTime = widget.initialTransactionDate ?? DateTime.now();

    _amountController = TextEditingController(
      text: widget.initialAmount != null
          ? widget.initialAmount!.toStringAsFixed(0)
          : '',
    );
    _titleController = TextEditingController(text: widget.initialTitle ?? '');
    _noteController = TextEditingController(text: widget.initialNote ?? '');
  }

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked == null) return;

    setState(() {
      _selectedDateTime = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _selectedDateTime.hour,
        _selectedDateTime.minute,
      );
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
    );

    if (picked == null) return;

    setState(() {
      _selectedDateTime = DateTime(
        _selectedDateTime.year,
        _selectedDateTime.month,
        _selectedDateTime.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    await widget.onSubmit(
      type: _selectedType,
      categoryId: _selectedCategoryId,
      amount: double.tryParse(_amountController.text.trim()) ?? 0,
      title: _titleController.text.trim(),
      note: _noteController.text.trim().isEmpty ? null : _noteController.text,
      transactionDate: _selectedDateTime,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Form(
      key: _formKey,
      child: ListView(
        children: [
          DropdownButtonFormField<String>(
            initialValue: _selectedType,
            decoration: InputDecoration(
              labelText: l10n.transactionType, // Loại giao dịch
              prefixIcon: Icon(Icons.swap_vert_circle_outlined),
            ),
            items: [
              DropdownMenuItem(
                value: 'expense',
                child: Text(l10n.expense), // Chi tiêu
              ),
              DropdownMenuItem(
                value: 'income',
                child: Text(l10n.income), // Thu nhâp
              ),
            ],
            onChanged: (value) {
              if (value == null) return;
              setState(() {
                _selectedType = value;

                final stillValid = _filteredCategories
                    .any((element) => element.id == _selectedCategoryId);
                if (!stillValid) {
                  _selectedCategoryId = null;
                }
              });
            },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            initialValue: _selectedCategoryId,
            decoration: InputDecoration(
              labelText: l10n.categories, // Danh mục
              prefixIcon: Icon(Icons.category_outlined),
            ),
            items: _filteredCategories
                .map(
                  (item) => DropdownMenuItem<int>(
                value: item.id,
                child: Text(item.name),
              ),
            )
                .toList(),
            onChanged: (value) {
              setState(() {
                _selectedCategoryId = value;
              });
            },
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _amountController,
            label: l10n.amountLabel, // Số tiền
            keyboardType: TextInputType.number,
            prefixIcon: Icons.payments_outlined,
            validator: (value) {
              final requiredError =
              Validators.required(value, fieldName: l10n.amountLabel); // Số tiền
              if (requiredError != null) return requiredError;

              final amount = double.tryParse(value!.trim());
              if (amount == null || amount <= 0) {
                return l10n.amountGreaterThanZero; // Số tiền phải lớn hơn 0
              }

              return null;
            },
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _titleController,
            label: l10n.title, // Tiêu đề
            prefixIcon: Icons.title,
            validator: (value) =>
                Validators.required(value, fieldName: l10n.title), // Tiêu đề
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _noteController,
            label: l10n.note, // Ghi chú
            prefixIcon: Icons.notes_outlined,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.date_range),
                  label: Text(
                    DateTimeHelper.formatDateOnly(_selectedDateTime),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickTime,
                  icon: const Icon(Icons.access_time),
                  label: Text(
                    DateTimeHelper.formatTimeOnly(_selectedDateTime),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          AppButton(
            text: widget.submitText,
            isLoading: widget.isSaving,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}