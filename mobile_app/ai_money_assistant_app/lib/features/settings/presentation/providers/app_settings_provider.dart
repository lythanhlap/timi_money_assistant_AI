import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/local_storage_service.dart';

final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService();
});

final appSettingsProvider =
StateNotifierProvider<AppSettingsNotifier, AppSettingsState>((ref) {
  final localStorage = ref.watch(localStorageServiceProvider);
  return AppSettingsNotifier(localStorage);
});

class AppSettingsState {
  final ThemeMode themeMode;
  final bool notificationsEnabled;
  final String languageCode;
  final bool isLoaded;

  const AppSettingsState({
    required this.themeMode,
    required this.notificationsEnabled,
    required this.languageCode,
    required this.isLoaded,
  });

  factory AppSettingsState.initial() {
    return const AppSettingsState(
      themeMode: ThemeMode.system,
      notificationsEnabled: true,
      languageCode: 'vi',
      isLoaded: false,
    );
  }

  AppSettingsState copyWith({
    ThemeMode? themeMode,
    bool? notificationsEnabled,
    String? languageCode,
    bool? isLoaded,
  }) {
    return AppSettingsState(
      themeMode: themeMode ?? this.themeMode,
      notificationsEnabled:
      notificationsEnabled ?? this.notificationsEnabled,
      languageCode: languageCode ?? this.languageCode,
      isLoaded: isLoaded ?? this.isLoaded,
    );
  }
}

class AppSettingsNotifier extends StateNotifier<AppSettingsState> {
  AppSettingsNotifier(this._localStorage)
      : super(AppSettingsState.initial()) {
    loadSettings();
  }

  final LocalStorageService _localStorage;

  Future<void> loadSettings() async {
    final savedTheme = await _localStorage.getThemeMode();
    final savedNotifications =
    await _localStorage.getNotificationsEnabled();
    final savedLanguage = await _localStorage.getLanguageCode();

    state = state.copyWith(
      themeMode: _mapThemeMode(savedTheme),
      notificationsEnabled: savedNotifications,
      languageCode: savedLanguage,
      isLoaded: true,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _localStorage.setThemeMode(_themeModeToString(mode));
    state = state.copyWith(themeMode: mode);
  }

  Future<void> setNotificationsEnabled(bool value) async {
    await _localStorage.setNotificationsEnabled(value);
    state = state.copyWith(notificationsEnabled: value);
  }

  Future<void> setLanguageCode(String code) async {
    await _localStorage.setLanguageCode(code);
    state = state.copyWith(languageCode: code);
  }

  ThemeMode _mapThemeMode(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  String _themeModeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }
}