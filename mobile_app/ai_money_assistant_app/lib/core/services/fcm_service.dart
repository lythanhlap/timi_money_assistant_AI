import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class FcmService {
  FcmService._();

  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static final FlutterLocalNotificationsPlugin _localNotifications =
  FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _androidChannel =
  AndroidNotificationChannel(
    'money_assistant_default',
    'Thông báo',
    description: 'Thông báo từ ứng dụng',
    importance: Importance.high,
  );

  // static Future<String?> init() async {
  //   await _requestPermission();
  //   await _initLocalNotification();
  //   await _setupForegroundListener();
  //
  //   final token = await _messaging.getToken();
  //
  //   FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
  //     // TODO: gửi newToken lên backend
  //     print("FCM Token Refreshed: $newToken");
  //   });
  //
  //   return token;
  // }

  static bool _initialized = false;

  static Future<String?> init({
    Future<void> Function(String token)? onTokenRefresh,
  }) async {
    await _requestPermission();
    await _initLocalNotification();

    if (!_initialized) {
      await _setupForegroundListener();

      FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
        print("FCM Token Refreshed: $newToken");

        if (onTokenRefresh != null) {
          await onTokenRefresh(newToken);
        }
      });

      _initialized = true;
    }

    final token = await _messaging.getToken();
    return token;
  }

  static Future<void> _requestPermission() async {
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  static Future<void> _initLocalNotification() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');

    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: DarwinInitializationSettings(),
    );

    // FIX cho bản 21.0.0: Sử dụng tham số đặt tên 'initializationSettings'
    await _localNotifications.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse details) {
        // Xử lý khi nhấn vào thông báo
        print("Payload: ${details.payload}");
      },
    );

    if (Platform.isAndroid) {
      await _localNotifications
          .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(_androidChannel);
    }

    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  static Future<void> _setupForegroundListener() async {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final notification = message.notification;

      if (notification == null) return;

      _localNotifications.show(
        id: notification.hashCode,
        title: notification.title,
        body: notification.body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _androidChannel.id,
            _androidChannel.name,
            channelDescription: _androidChannel.description,
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        payload: message.data.toString(),
      );
    });
  }
}