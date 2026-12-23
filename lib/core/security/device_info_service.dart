import 'dart:math';
import 'package:android_id/android_id.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import '../storage/secure_storage_service.dart';

class DeviceInfoService {
  DeviceInfoService({
    required this.storageService,
    DeviceInfoPlugin? deviceInfo,
    AndroidId? androidId,
  })  : _deviceInfo = deviceInfo ?? DeviceInfoPlugin(),
        _androidId = androidId ?? const AndroidId();

  final SecureStorageService storageService;
  final DeviceInfoPlugin _deviceInfo;
  final AndroidId _androidId;

  /// Returns a stable hardware identifier for anti-buddy-punching device binding.
  Future<String> getDeviceId() async {
    final cached = await storageService.getDeviceId();
    if (cached != null && cached.isNotEmpty) {
      return cached;
    }

    String resolvedId = '';

    try {
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        resolvedId = (await _androidId.getId())?.trim() ?? '';
      } else if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
        final ios = await _deviceInfo.iosInfo;
        resolvedId = ios.identifierForVendor ?? '';
      }
    } catch (_) {
      resolvedId = '';
    }

    if (resolvedId.isEmpty) {
      final rng = Random.secure();
      final bytes = List<int>.generate(12, (_) => rng.nextInt(256));
      final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
      resolvedId = 'DEV-$hex';
    }

    await storageService.saveDeviceId(resolvedId);
    return resolvedId;
  }
}
