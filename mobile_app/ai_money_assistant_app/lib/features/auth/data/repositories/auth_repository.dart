import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/auth_response_model.dart';
import '../models/auth_user_model.dart';
import '../models/login_request.dart';
import '../models/register_request.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final remote = ref.watch(authRemoteDataSourceProvider);
  final storage = ref.watch(secureStorageServiceProvider);
  return AuthRepository(remote, storage);
});

class AuthRepository {
  AuthRepository(this._remote, this._storage);

  final AuthRemoteDataSource _remote;
  final SecureStorageService _storage;

  Future<AuthResponseModel> login(LoginRequest request) async {
    final result = await _remote.login(request);
    await _storage.saveAccessToken(result.token);
    return result;
  }

  Future<AuthUserModel> register(RegisterRequest request) {
    return _remote.register(request);
  }

  Future<AuthUserModel> getMe() {
    return _remote.getMe();
  }

  Future<String?> getSavedToken() {
    return _storage.getAccessToken();
  }

  Future<void> logout() async {
    await _storage.clearAll();
  }

  Future<AuthResponseModel> googleLogin(
      String idToken,
      ) async {
    final result = await _remote.googleLogin(idToken);

    await _storage.saveAccessToken(result.token);

    return result;
  }


}