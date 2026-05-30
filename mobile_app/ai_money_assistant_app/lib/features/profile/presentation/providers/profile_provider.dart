import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/models/change_password_request.dart';
import '../../data/models/update_profile_request.dart';
import '../../data/models/user_profile_model.dart';
import '../../data/repositories/profile_repository.dart';

final profileProvider =
StateNotifierProvider<ProfileNotifier, ProfileState>((ref) {
  final repository = ref.watch(profileRepositoryProvider);
  return ProfileNotifier(repository);
});

class ProfileState {
  final bool isLoading;
  final bool isSaving;
  final UserProfileModel? profile;
  final String? errorMessage;
  final String? successMessage;

  const ProfileState({
    required this.isLoading,
    required this.isSaving,
    this.profile,
    this.errorMessage,
    this.successMessage,
  });

  factory ProfileState.initial() {
    return const ProfileState(
      isLoading: false,
      isSaving: false,
      profile: null,
      errorMessage: null,
      successMessage: null,
    );
  }

  ProfileState copyWith({
    bool? isLoading,
    bool? isSaving,
    UserProfileModel? profile,
    String? errorMessage,
    String? successMessage,
  }) {
    return ProfileState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      profile: profile ?? this.profile,
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }
}

class ProfileNotifier extends StateNotifier<ProfileState> {
  ProfileNotifier(this._repository) : super(ProfileState.initial());

  final ProfileRepository _repository;

  Future<void> fetchProfile() async {
    try {
      state = state.copyWith(
        isLoading: true,
        errorMessage: null,
        successMessage: null,
      );

      final profile = await _repository.getProfile();

      state = state.copyWith(
        isLoading: false,
        profile: profile,
      );
    } on DioException catch (e) {
      final err = e.error;
      state = state.copyWith(
        isLoading: false,
        errorMessage: err is ApiException ? err.message : 'Không tải được hồ sơ',
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Không tải được hồ sơ',
      );
    }
  }

  Future<bool> updateProfile({
    required String fullName,
    String? phone,
  }) async {
    try {
      state = state.copyWith(
        isSaving: true,
        errorMessage: null,
        successMessage: null,
      );

      final updated = await _repository.updateProfile(
        UpdateProfileRequest(
          fullName: fullName.trim(),
          phone: phone?.trim().isEmpty == true ? null : phone?.trim(),
        ),
      );

      state = state.copyWith(
        isSaving: false,
        profile: updated,
        successMessage: 'Cập nhật hồ sơ thành công',
      );

      return true;
    } on DioException catch (e) {
      final err = e.error;
      state = state.copyWith(
        isSaving: false,
        errorMessage:
        err is ApiException ? err.message : 'Cập nhật hồ sơ thất bại',
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Cập nhật hồ sơ thất bại',
      );
      return false;
    }
  }

  Future<bool> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    if(oldPassword == newPassword){
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Mật khẩu mới không được trùng với mật khẩu cũ'
      );
      return false;
    }

    try {
      state = state.copyWith(
        isSaving: true,
        errorMessage: null,
        successMessage: null,
      );

      await _repository.changePassword(
        ChangePasswordRequest(
          oldPassword: oldPassword,
          newPassword: newPassword,
        ),
      );

      state = state.copyWith(
        isSaving: false,
        successMessage: 'Đổi mật khẩu thành công',
      );

      return true;
    } on DioException catch (e) {
      final err = e.error;
      state = state.copyWith(
        isSaving: false,
        errorMessage:
        err is ApiException ? err.message : 'Đổi mật khẩu thất bại',
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Đổi mật khẩu thất bại',
      );
      return false;
    }
  }

  Future<bool> updateAvatar(File file) async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);

      final updatedUser = await _repository.updateAvatar(file);

      state = state.copyWith(
        isLoading: false,
        profile: updatedUser,
      );

      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );

      return false;
    }
  }

  void clearMessages() {
    state = state.copyWith(
      errorMessage: null,
      successMessage: null,
    );
  }
}