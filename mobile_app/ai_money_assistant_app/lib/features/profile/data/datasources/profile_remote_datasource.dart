import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/network/dio_client.dart';
import '../models/change_password_request.dart';
import '../models/update_profile_request.dart';
import '../models/user_profile_model.dart';

final profileRemoteDataSourceProvider =
Provider<ProfileRemoteDataSource>((ref) {
  final dio = ref.watch(dioProvider);
  return ProfileRemoteDataSource(dio);
});

class ProfileRemoteDataSource {
  ProfileRemoteDataSource(this._dio);

  final Dio _dio;

  Future<UserProfileModel> getProfile() async {
    final response = await _dio.get(ApiConstants.profile);

    final apiResponse = ApiResponse<UserProfileModel>.fromJson(
      response.data as Map<String, dynamic>,
          (value) => UserProfileModel.fromJson(value as Map<String, dynamic>),
    );

    return apiResponse.data!;
  }

  Future<UserProfileModel> updateProfile(UpdateProfileRequest request) async {
    final response = await _dio.put(
      ApiConstants.profile,
      data: request.toJson(),
    );

    final apiResponse = ApiResponse<UserProfileModel>.fromJson(
      response.data as Map<String, dynamic>,
          (value) => UserProfileModel.fromJson(value as Map<String, dynamic>),
    );

    return apiResponse.data!;
  }

  Future<void> changePassword(ChangePasswordRequest request) async {
    final response = await _dio.put(
      ApiConstants.changePassword,
      data: request.toJson(),
    );

    ApiResponse<void>.fromJson(
      response.data as Map<String, dynamic>,
      null,
    );
  }

  //updateAvatar
  Future<UserProfileModel> updateAvatar(File file) async {
    final formData = FormData.fromMap({
      'avatar': await MultipartFile.fromFile(
        file.path,
        filename: file.path.split('/').last,
      ),
    });

    final response = await _dio.put(
      '/users/avatar',
      data: formData,
    );

    return UserProfileModel.fromJson(response.data['data']);
  }
}