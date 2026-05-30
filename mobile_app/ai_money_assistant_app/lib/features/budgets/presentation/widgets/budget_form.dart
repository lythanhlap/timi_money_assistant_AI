import 'package:flutter/material.dart';

import '../../../../core/utils/date_time_helper.dart';
import '../../../../core/utils/validators.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../categories/data/models/category_model.dart';

class BudgetForm extends StatefulWidget {
  const BudgetForm({
    super.key,
    required this.categories,
    required this.isSaving,
    required this.onSubmit,
    this.initialCategoryId,
    this.initialAmountLimit,
    this.initialStartDate,
    this.initialEndDate,
    this.submitText = 'Lưu',
  });

  final List<CategoryModel> categories;
  final bool isSaving;
  final Future<void> Function({
  required int categoryId,
  required double amountLimit,
  required DateTime startDate,
  required DateTime endDate,
  }) onSubmit;

  final int? initialCategoryId;
  final double? initialAmountLimit;
  final DateTime? initialStartDate;
  final DateTime? initialEndDate;
  final String submitText;

  @override
  State<BudgetForm> createState() => _BudgetFormState();
}

class _BudgetFormState extends State<BudgetForm> {
  final _formKey = GlobalKey<FormState>();
  int? _selectedCategoryId;
  late DateTime _startDate;
  late DateTime _endDate;
  late final TextEditingController _amountController;

  List<CategoryModel> get _expenseCategories =>
      widget.categories.where((e) => e.type == 'expense').toList();

  @override
  void initState() {
    super.initState();
    _selectedCategoryId = widget.initialCategoryId;
    _startDate = widget.initialStartDate ?? DateTime.now();
    _endDate = widget.initialEndDate ?? DateTime.now();
    _amountController = TextEditingController(
      text: widget.initialAmountLimit != null
          ? widget.initialAmountLimit!.toStringAsFixed(0)
          : '',
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        _startDate = picked;
        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate;
        }
      });
    }
  }

  Future<void> _pickEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate,
      firstDate: _startDate,
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        _endDate = picked;
      });
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) return;

    await widget.onSubmit(
      categoryId: _selectedCategoryId!,
      amountLimit: double.tryParse(_amountController.text.trim()) ?? 0,
      startDate: _startDate,
      endDate: _endDate,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Form(
      key: _formKey,
      child: ListView(
        children: [
          DropdownButtonFormField<int>(
            initialValue: _selectedCategoryId,
            decoration: InputDecoration(
              labelText: l10n.expenseCategory, // Danh mục chi tiêu
              prefixIcon: Icon(Icons.category_outlined),
            ),
            items: _expenseCategories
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
            validator: (value) {
              if (value == null) return l10n.selectCategoryRequired;  // Vui lòng chọn danh mục
              return null;
            },
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _amountController,
            label: l10n.budgetLimit,  // Hạn mức ngân sách
            keyboardType: TextInputType.number,
            prefixIcon: Icons.payments_outlined,
            validator: (value) {
              final requiredError =
              Validators.required(value, fieldName: l10n.limitRequired); // Hạn mức
              if (requiredError != null) return requiredError;

              final amount = double.tryParse(value!.trim());
              if (amount == null || amount <= 0) {
                return l10n.limitMustBeGreaterThanZero; //Hạn mức phải lớn hơn 0
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickStartDate,
                  icon: const Icon(Icons.date_range),
                  label: Text(DateTimeHelper.formatDateOnly(_startDate)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickEndDate,
                  icon: const Icon(Icons.event),
                  label: Text(DateTimeHelper.formatDateOnly(_endDate)),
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