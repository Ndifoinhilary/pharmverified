import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:device_info_plus/device_info_plus.dart';

abstract final class DeviceIdService {
  static Future<String> getAnonymousDeviceId() async {
    final deviceInfo = DeviceInfoPlugin();
    String rawId;
    if (Platform.isAndroid) {
      final info = await deviceInfo.androidInfo;
      rawId = info.id;
    } else {
      final info = await deviceInfo.iosInfo;
      rawId = info.identifierForVendor ?? 'unknown';
    }

    // HMAC with a fixed salt — prevents reverse-lookup of raw device ID
    const salt = 'pharmachain-device-v1';
    final key = utf8.encode(salt);
    final bytes = utf8.encode(rawId);
    return Hmac(sha256, key).convert(bytes).toString();
  }
}
