import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/models/auth_user_model.dart';
import '../../data/models/login_request.dart';
import '../../data/models/register_request.dart';
import '../../data/repositories/auth_repository.dart';
import 'package:google_sign_in/google_sign_in.dart';

final authProvider =
StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthNotifier(repository);
});

class AuthState {
  final bool isLoading;
  final bool isAuthenticated;
  final AuthUserModel? user;
  final String? errorMessage;
  final bool isRestoringSession;

  const AuthState({
    required this.isLoading,
    required this.isAuthenticated,
    required this.isRestoringSession,
    this.user,
    this.errorMessage,
  });

  factory AuthState.initial() {
    return const AuthState(
      isLoading: false,
      isRestoringSession: true,
      isAuthenticated: false,
      user: null,
      errorMessage: null,
    );
  }

  AuthState copyWith({
    bool? isLoading,
    bool? isAuthenticated,
    bool? isRestoringSession,
    AuthUserModel? user,
    String? errorMessage,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isRestoringSession: isRestoringSession ?? this.isRestoringSession,
      user: user ?? this.user,
      errorMessage: errorMessage,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._repository) : super(AuthState.initial());

  final AuthRepository _repository;

  String _getDioMessage(DioException e, String fallback) {
    final data = e.response?.data;

    if (data is Map<String, dynamic>) {
      final errors = data['errors'];

      if (errors is List && errors.isNotEmpty) {
        final first = errors.first;
        if (first is Map && first['message'] != null) {
          return first['message'].toString();
        }
      }

      return (data['message'] ?? fallback).toString();
    }

    return e.message ?? fallback;
  }


  Future<void> restoreSession() async {
    try {
      print('AUTH: restoreSession start');
      state = state.copyWith(isRestoringSession: true, errorMessage: null);

      final token = await _repository.getSavedToken();
      print('AUTH: token = $token');

      if (token == null || token.isEmpty) {
        print('AUTH: no token -> unauthenticated');
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: false,
          isRestoringSession: false,
          user: null,
        );
        return;
      }

      print('AUTH: calling getMe...');
      final user = await _repository.getMe();
      print('AUTH: getMe success ${user.email}');

      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        isRestoringSession: false,
        user: user,
      );
    } catch (e, st) {
      print('AUTH: restoreSession error = $e');
      print(st);

      await _repository.logout();
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: false,
        user: null,
        errorMessage: null,
      );
    }
  }

  Future<bool> login({required String email, required String password,}) async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);

      final result = await _repository.login(
        LoginRequest(
          email: email.trim(),
          password: password,
        ),
      );

      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        user: result.user,
      );
      return true;
    } on DioException catch (e) {
      final err = e.error;
      if (err is ApiException) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: _getDioMessage(e, 'Đăng nhập thất bại'),
          isAuthenticated: false,
        );
      }
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Đăng nhập thất bại',
        isAuthenticated: false,
      );
      return false;
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
  }) async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);

      await _repository.register(
        RegisterRequest(
          fullName: fullName.trim(),
          email: email.trim(),
          password: password,
          phone: phone?.trim().isEmpty == true ? null : phone?.trim(),
        ),
      );

      state = state.copyWith(isLoading: false);
      return true;
    } on DioException catch (e) {
      print('REGISTER RETURN FALSE');

      state = state.copyWith(
        isLoading: false,
        errorMessage: _getDioMessage(e, 'Đăng ký thất bại'),
      );

      return false;
    } catch (e) {
      print('REGISTER CATCH RETURN FALSE: $e');

      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Đăng ký thất bại',
      );

      return false;
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    state = state.copyWith(
      isLoading: false,
      isAuthenticated: false,
      user: null,
      errorMessage: null,
    );
  }

  Future<bool> loginWithGoogle() async {
    try {
      state = state.copyWith(
        isLoading: true,
        errorMessage: null,
      );
      final GoogleSignIn googleSignIn =
      GoogleSignIn.instance;
      await googleSignIn.initialize();
      final googleUser =
      await googleSignIn.authenticate();
      final googleAuth = googleUser.authentication;
      final idToken = googleAuth.idToken;
      if (idToken == null) {
        throw Exception(
        'Không lấy được Google ID Token',
        );
      }
      final result =
      await _repository.googleLogin(idToken);
      state = state.copyWith(
      isLoading: false,
      isAuthenticated: true,
      user: result.user,
      );

      return true;

    } catch (e) {
      print(e);
      state = state.copyWith(
      isLoading: false,
      errorMessage: 'Đăng nhập Google thất bại',
      isAuthenticated: false,
      );

      return false;
    }
  }


  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}