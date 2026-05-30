import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/datasources/device_token_remote_datasource.dart';
import '../../data/datasources/notification_remote_datasource.dart';
import '../../data/models/device_token_request.dart';
import '../../data/models/notification_model.dart';
import '../../data/repositories/device_token_repository.dart';
import '../../data/repositories/notification_repository.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  final dio = ref.read(dioProvider);
  return NotificationRepository(NotificationRemoteDataSource(dio));
});

final deviceTokenRepositoryProvider = Provider<DeviceTokenRepository>((ref) {
  final dio = ref.read(dioProvider);
  return DeviceTokenRepository(DeviceTokenRemoteDataSource(dio));
});

class NotificationState {
  final bool isLoading;
  final bool isSavingToken;
  final List<NotificationModel> items;
  final NotificationModel? selected;
  final String? errorMessage;

  const NotificationState({
    this.isLoading = false,
    this.isSavingToken = false,
    this.items = const [],
    this.selected,
    this.errorMessage,
  });

  int get unreadCount => items.where((item) => !item.isRead).length;

  NotificationState copyWith({
    bool? isLoading,
    bool? isSavingToken,
    List<NotificationModel>? items,
    NotificationModel? selected,
    String? errorMessage,
    bool clearError = false,
    bool clearSelected = false,
  }) {
    return NotificationState(
      isLoading: isLoading ?? this.isLoading,
      isSavingToken: isSavingToken ?? this.isSavingToken,
      items: items ?? this.items,
      selected: clearSelected ? null : selected ?? this.selected,
      errorMessage: clearError ? null : errorMessage,
    );
  }
}

class NotificationNotifier extends StateNotifier<NotificationState> {
  NotificationNotifier({
    required this.notificationRepository,
    required this.deviceTokenRepository,
  }) : super(const NotificationState());

  final NotificationRepository notificationRepository;
  final DeviceTokenRepository deviceTokenRepository;

  Future<void> fetchAll() async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final items = await notificationRepository.getAll();
      state = state.copyWith(isLoading: false, items: items, clearError: true);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> getDetail(int id) async {
    state = state.copyWith(isLoading: true, clearError: true, clearSelected: true);

    try {
      final item = await notificationRepository.getById(id);
      state = state.copyWith(isLoading: false, selected: item, clearError: true);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> markAsRead(int id) async {
    try {
      final updated = await notificationRepository.markAsRead(id);

      final items = state.items.map((item) {
        return item.id == id ? updated : item;
      }).toList();

      state = state.copyWith(
        items: items,
        selected: state.selected?.id == id ? updated : state.selected,
        clearError: true,
      );
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }

  Future<void> saveFcmToken({
    required String fcmToken,
    String? deviceName,
    String? platform,
  }) async {
    if (fcmToken.trim().isEmpty) return;

    final resolvedPlatform = platform ?? (Platform.isIOS ? 'ios' : 'android');

    state = state.copyWith(isSavingToken: true, clearError: true);

    try {
      await deviceTokenRepository.save(
        DeviceTokenRequest(
          fcmToken: fcmToken.trim(),
          platform: resolvedPlatform,
          deviceName: deviceName,
        ),
      );

      state = state.copyWith(isSavingToken: false, clearError: true);
    } catch (e) {
      state = state.copyWith(isSavingToken: false, errorMessage: e.toString());
    }
  }

  Future<void> sendReminder({String? title, String? content}) async {
    await notificationRepository.sendReminder(title: title, content: content);
    await fetchAll();
  }

  Future<void> sendBudgetWarning({String? title, String? content}) async {
    await notificationRepository.sendBudgetWarning(title: title, content: content);
    await fetchAll();
  }

  Future<void> sendBudgetExceeded({String? title, String? content}) async {
    await notificationRepository.sendBudgetExceeded(title: title, content: content);
    await fetchAll();
  }

  void clearSelected() {
    state = state.copyWith(clearSelected: true);
  }
}

final notificationProvider =
    StateNotifierProvider<NotificationNotifier, NotificationState>((ref) {
  return NotificationNotifier(
    notificationRepository: ref.read(notificationRepositoryProvider),
    deviceTokenRepository: ref.read(deviceTokenRepositoryProvider),
  );
});
