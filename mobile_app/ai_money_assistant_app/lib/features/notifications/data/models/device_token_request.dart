class DeviceTokenRequest {
  final String fcmToken;
  final String platform;
  final String? deviceName;

  const DeviceTokenRequest({
    required this.fcmToken,
    required this.platform,
    this.deviceName,
  });

  Map<String, dynamic> toJson() {
    return {
      'fcm_token': fcmToken,
      'platform': platform,
      'device_name': deviceName,
    };
  }
}
