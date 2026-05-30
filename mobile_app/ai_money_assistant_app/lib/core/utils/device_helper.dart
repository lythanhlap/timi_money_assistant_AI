import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';

class DeviceHelper {
  static Future<String> getDeviceName() async {
    final deviceInfo = DeviceInfoPlugin();

    if (Platform.isAndroid) {
      final android = await deviceInfo.androidInfo;

      return '${android.manufacturer} ${android.model}';
    }

    if (Platform.isIOS) {
      final ios = await deviceInfo.iosInfo;

      return ios.name;
    }

    return 'Unknown Device';
  }

  static String getPlatform() {
    if (Platform.isIOS) return 'ios';
    return 'android';
  }
}