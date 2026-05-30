import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../providers/profile_provider.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  File? _selectedAvatar;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final profile = ref.read(profileProvider).profile;
    if (profile != null) {
      _fullNameController.text = profile.fullName;
      _phoneController.text = profile.phone ?? '';
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (picked == null) return;

    setState(() {
      _selectedAvatar = File(picked.path);
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    // final ok = await ref.read(profileProvider.notifier).updateProfile(
    //   fullName: _fullNameController.text,
    //   phone: _phoneController.text,
    // );
    bool ok = await ref.read(profileProvider.notifier).updateProfile(
      fullName: _fullNameController.text,
      phone: _phoneController.text,
    );

    if (ok && _selectedAvatar != null) {
      ok = await ref.read(profileProvider.notifier).updateAvatar(_selectedAvatar!);
    }

    if (!mounted) return;

    final state = ref.read(profileProvider);

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.successMessage ?? 'Cập nhật thành công')),
      );
      Navigator.pop(context);
      return;
    }

    if (state.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.errorMessage!)),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chỉnh sửa hồ sơ'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                Center(
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 52,
                        backgroundImage: _selectedAvatar != null
                            ? FileImage(_selectedAvatar!)
                            : (state.profile?.avatar != null &&
                            state.profile!.avatar!.isNotEmpty)
                            ? NetworkImage(state.profile!.avatar!) as ImageProvider
                            : null,
                        child: _selectedAvatar == null &&
                            (state.profile?.avatar == null ||
                                state.profile!.avatar!.isEmpty)
                            ? const Icon(Icons.person, size: 52)
                            : null,
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: InkWell(
                          onTap: _pickAvatar,
                          borderRadius: BorderRadius.circular(20),
                          child: const CircleAvatar(
                            radius: 18,
                            child: Icon(Icons.camera_alt, size: 18),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                AppTextField(
                  controller: _fullNameController,
                  label: 'Họ và tên',
                  prefixIcon: Icons.person_outline,
                  validator: (value) =>
                      Validators.required(value, fieldName: 'Họ và tên'),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _phoneController,
                  label: 'Số điện thoại',
                  keyboardType: TextInputType.phone,
                  prefixIcon: Icons.phone_outlined,
                ),
                const SizedBox(height: 24),
                AppButton(
                  text: 'Lưu thay đổi',
                  isLoading: state.isSaving,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}