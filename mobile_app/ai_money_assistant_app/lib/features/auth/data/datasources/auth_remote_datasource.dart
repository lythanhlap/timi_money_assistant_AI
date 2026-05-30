import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/network/dio_client.dart';
import '../models/auth_response_model.dart';
import '../models/auth_user_model.dart';
import '../models/login_request.dart';
import '../models/register_request.dart';

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  final dio = ref.watch(dioProvider);
  return AuthRemoteDataSource(dio);
});

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._dio);

  final Dio _dio;

  Future<AuthResponseModel> login(LoginRequest request) async {
    final response = await _dio.post(
      ApiConstants.login,
      data: request.toJson(),
    );

    final apiResponse = ApiResponse<AuthResponseModel>.fromJson(
      response.data as Map<String, dynamic>,
          (value) => AuthResponseModel.fromJson(value as Map<String, dynamic>),
    );

    return apiResponse.data!;
  }

  // Future<AuthUserModel> register(RegisterRequest request) async {
  //   print('REGISTER REQUEST: ${request.toJson()}');
  //   final response = await _dio.post(
  //     ApiConstants.register,
  //     data: request.toJson(),
  //   );
  //
  //   print('REGISTER RESPONSE: ${response.data}');
  //   final apiResponse = ApiResponse<AuthUserModel>.fromJson(
  //     response.data as Map<String, dynamic>,
  //         (value) => AuthUserModel.fromJson(value as Map<String, dynamic>),
  //   );
  //
  //   return apiResponse.data!;
  // }

  Future<AuthUserModel> register(RegisterRequest request) async {
    try {
      print('REGISTER REQUEST: ${request.toJson()}');

      final response = await _dio.post(
        ApiConstants.register,
        data: request.toJson(),
      );

      print('REGISTER STATUS: ${response.statusCode}');
      print('REGISTER RESPONSE: ${response.data}');

      final apiResponse = ApiResponse<AuthUserModel>.fromJson(
        response.data as Map<String, dynamic>,
            (value) => AuthUserModel.fromJson(value as Map<String, dynamic>),
      );

      return apiResponse.data!;
    } on DioException catch (e) {
      print('REGISTER DIO ERROR: ${e.response?.statusCode}');
      print('REGISTER DIO DATA: ${e.response?.data}');
      print('REGISTER DIO ERROR OBJ: ${e.error}');
      rethrow;
    } catch (e) {
      print('REGISTER UNKNOWN ERROR: $e');
      rethrow;
    }
  }

  Future<AuthUserModel> getMe() async {
    final response = await _dio.get(ApiConstants.me);

    final apiResponse = ApiResponse<AuthUserModel>.fromJson(
      response.data as Map<String, dynamic>,
          (value) => AuthUserModel.fromJson(value as Map<String, dynamic>),
    );

    return apiResponse.data!;
  }

  Future<AuthResponseModel> googleLogin(
      String idToken,
      ) async {
    final response = await _dio.post(
      ApiConstants.googleLogin,
      data: {
        'id_token': idToken,
      },
    );

    final apiResponse =
    ApiResponse<AuthResponseModel>.fromJson(
      response.data as Map<String, dynamic>,
          (value) => AuthResponseModel.fromJson(
        value as Map<String, dynamic>,
      ),
    );

    return apiResponse.data!;
  }

}