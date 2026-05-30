import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../models/device_token_request.dart';

class DeviceTokenRemoteDataSource {
  final Dio dio;

  const DeviceTokenRemoteDataSource(this.dio);

  Future<Map<String, dynamic>> save(DeviceTokenRequest request) async {
    final response = await dio.post(
      ApiConstants.deviceTokens,
      data: request.toJson(),
    );

    return Map<String, dynamic>.from(response.data['data'] as Map);
  }

  Future<Map<String, dynamic>> update(int id, DeviceTokenRequest request) async {
    final response = await dio.put(
      '${ApiConstants.deviceTokens}/$id',
      data: request.toJson(),
    );

    return Map<String, dynamic>.from(response.data['data'] as Map);
  }

  Future<void> delete(int id) async {
    await dio.delete('${ApiConstants.deviceTokens}/$id');
  }

  Future<void> createToken({required String fcmToken, required String deviceName, required String platform,}) async {
    await dio.post(
      '/device-tokens',
      data: {
        'fcm_token': fcmToken,
        'device_name': deviceName,
        'platform': platform,
      },
    );
  }

  Future<void> logoutCurrentDevice(String fcmToken) async {
    await dio.post(
      '/device-tokens/logout',
      data: {
        'fcm_token': fcmToken,
      },
    );
  }


}
