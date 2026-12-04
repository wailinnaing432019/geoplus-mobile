import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../network/dio_client.dart';
import '../security/device_info_service.dart';
import '../security/location_security_service.dart';
import '../storage/secure_storage_service.dart';

final secureStorageServiceProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

final deviceInfoServiceProvider = Provider<DeviceInfoService>((ref) {
  return DeviceInfoService(
    storageService: ref.watch(secureStorageServiceProvider),
  );
});

final locationSecurityServiceProvider = Provider<LocationSecurityService>((ref) {
  return LocationSecurityService();
});

final dioClientProvider = Provider<DioClient>((ref) {
  return DioClient(
    storageService: ref.watch(secureStorageServiceProvider),
    deviceInfoService: ref.watch(deviceInfoServiceProvider),
  );
});
