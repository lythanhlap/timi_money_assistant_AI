import 'package:ai_money_assistant_app/l10n/app_localizations.dart';
import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/material.dart';

import '../../../../core/utils/icon_color_helper.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import 'material_icon_picker_bottom_sheet.dart';

class CategoryForm extends StatefulWidget {
  const CategoryForm({
    super.key,
    required this.onSubmit,
    this.isSaving = false,
    this.initialName,
    this.initialType = 'expense',
    this.initialIcon,
    this.initialColor,
    this.submitText = 'Lưu',
    this.lockType = false, // them
  });

  final Future<void> Function({
  required String name,
  required String type,
  String? icon,
  String? color,
  }) onSubmit;

  final bool isSaving;
  final String? initialName;
  final String initialType;
  final String? initialIcon;
  final String? initialColor;
  final String submitText;
  final bool lockType;

  @override
  State<CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends State<CategoryForm> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late String _selectedType;
  String? _selectedIconKey;
  late Color _selectedColor;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName ?? '');
    _selectedType = widget.initialType;
    _selectedIconKey = widget.initialIcon;
    _selectedColor = IconColorHelper.hexToColor(widget.initialColor);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickIcon() async {
    final selected = await MaterialIconPickerBottomSheet.show(
      context,
      initialSelectedKey: _selectedIconKey,
    );

    if (selected != null) {
      setState(() {
        _selectedIconKey = selected;
      });
    }
  }

  Future<void> _pickColor() async {
    Color tempColor = _selectedColor;

    final l10n = AppLocalizations.of(context)!;

    final bool? isPicked = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(l10n.chooseColor), // 'Chọn màu'
          content: SingleChildScrollView(
            child: ColorPicker(
              color: tempColor,
              onColorChanged: (Color color) {
                tempColor = color;
              },
              width: 40,
              height: 40,
              borderRadius: 20,
              spacing: 10,
              runSpacing: 10,
              wheelDiameter: 180,
              enableShadesSelection: true,
              pickersEnabled: const <ColorPickerType, bool>{
                ColorPickerType.wheel: true,
                ColorPickerType.primary: true,
                ColorPickerType.accent: false,
                ColorPickerType.both: false,
                ColorPickerType.bw: false,
                ColorPickerType.custom: false,
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel), // Hủy
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.choose), // Chọn
            ),
          ],
        );
      },
    );

    if (isPicked == true) {
      setState(() {
        _selectedColor = tempColor;
      });
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    await widget.onSubmit(
      name: _nameController.text,
      type: _selectedType,
      icon: _selectedIconKey,
      color: IconColorHelper.colorToHex(_selectedColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorHex = IconColorHelper.colorToHex(_selectedColor);
    final previewIcon = IconColorHelper.stringToIconData(_selectedIconKey);

    final l10n = AppLocalizations.of(context)!;

    return Form(
      key: _formKey,
      child: ListView(
        children: [
          AppTextField(
            controller: _nameController,
            label: l10n.categoryName, // 'Tên danh mục'
            prefixIcon: Icons.category_outlined,
            validator: (value) =>
                Validators.required(value, fieldName: l10n.categoryName), // 'Tên danh mục'
          ),
          const SizedBox(height: 16),
          // DropdownButtonFormField<String>(
          //   initialValue: _selectedType,
          //   decoration: const InputDecoration(
          //     labelText: 'Loại danh mục',
          //     prefixIcon: Icon(Icons.swap_vert_circle_outlined),
          //   ),
          //   items: const [
          //     DropdownMenuItem(
          //       value: 'expense',
          //       child: Text('Chi tiêu'),
          //     ),
          //     DropdownMenuItem(
          //       value: 'income',
          //       child: Text('Thu nhập'),
          //     ),
          //   ],
          //   onChanged: (value) {
          //     if (value == null) return;
          //     setState(() {
          //       _selectedType = value;
          //     });
          //   },
          // ),
          IgnorePointer(
            ignoring: widget.lockType,
            child: Opacity(
              opacity: widget.lockType ? 0.5 : 1,
              child: DropdownButtonFormField<String>(
                initialValue: _selectedType,
                decoration: InputDecoration(
                  labelText: l10n.categoryType, // 'Loại danh mục'
                  prefixIcon: Icon(Icons.swap_vert_circle_outlined),
                ),
                items: [
                  DropdownMenuItem(
                    value: 'expense',
                    child: Text(l10n.expense), // 'Chi tiêu'
                  ),
                  DropdownMenuItem(
                    value: 'income',
                    child: Text(l10n.income), // 'Thu nhập'
                  ),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _selectedType = value;
                  });
                },
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Icon',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: _selectedColor.withValues(alpha: 0.15),
                child: Icon(
                  previewIcon,
                  color: _selectedColor,
                ),
              ),
              title: Text(l10n.chooseIcon), // 'Chọn icon'
              subtitle: Text(
                _selectedIconKey == null
                    ? l10n.chooseIconSubtitle // 'Bấm để mở danh sách icon có tìm kiếm'
                    : l10n.selectedIcon(_selectedIconKey ?? l10n.someThingWentWrong), // 'Đã chọn: $_selectedIconKey'
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: _pickIcon,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            // 'Màu sắc',
            l10n.color,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: _selectedColor,
              ),
              title: Text(l10n.chooseColor), // 'Chọn màu'
              subtitle: Text(colorHex),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: _pickColor,
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: _selectedColor.withValues(alpha: 0.15),
                    child: Icon(
                      previewIcon,
                      color: _selectedColor,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _nameController.text.trim().isEmpty
                              ? l10n.categoryPreview // 'Xem trước danh mục'
                              : _nameController.text.trim(),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          // _selectedType == 'income'
                          //     ? 'Danh mục thu nhập'
                          //     : 'Danh mục chi tiêu',
                          _selectedType == 'income'
                              ? l10n.incomeCategoryLabel // 'Danh mục thu nhập'
                              : l10n.expenseCategoryLabel, // 'Danh mục chi tiêu'
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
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