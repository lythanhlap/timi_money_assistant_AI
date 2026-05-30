import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../datasources/profile_remote_datasource.dart';
import '../models/change_password_request.dart';
import '../models/update_profile_request.dart';
import '../models/user_profile_model.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final remote = ref.watch(profileRemoteDataSourceProvider);
  return ProfileRepository(remote);
});

class ProfileRepository {
  ProfileRepository(this._remote);

  final ProfileRemoteDataSource _remote;

  Future<UserProfileModel> getProfile() {
    return _remote.getProfile();
  }

  Future<UserProfileModel> updateProfile(UpdateProfileRequest request) {
    return _remote.updateProfile(request);
  }

  Future<void> changePassword(ChangePasswordRequest request) {
    return _remote.changePassword(request);
  }

  Future<UserProfileModel> updateAvatar(File file) {
    return _remote.updateAvatar(file);
  }
}