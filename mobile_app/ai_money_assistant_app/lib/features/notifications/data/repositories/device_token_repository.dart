import '../datasources/device_token_remote_datasource.dart';
import '../models/device_token_request.dart';

class DeviceTokenRepository {
  final DeviceTokenRemoteDataSource remoteDataSource;

  const DeviceTokenRepository(this.remoteDataSource);

  Future<Map<String, dynamic>> save(DeviceTokenRequest request) {
    return remoteDataSource.save(request);
  }

  Future<Map<String, dynamic>> update(int id, DeviceTokenRequest request) {
    return remoteDataSource.update(id, request);
  }

  Future<void> delete(int id) {
    return remoteDataSource.delete(id);
  }

  Future<void> saveToken({required String fcmToken, required String deviceName, required String platform,}) async {
    await remoteDataSource.createToken(
      fcmToken: fcmToken,
      deviceName: deviceName,
      platform: platform,
    );
  }

  Future<void> logoutCurrentDevice(String fcmToken) {
    return remoteDataSource.logoutCurrentDevice(fcmToken);
  }

}