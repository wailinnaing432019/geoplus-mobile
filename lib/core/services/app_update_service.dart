import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

import '../constants/api_endpoints.dart';
import '../network/dio_client.dart';
import '../providers/core_providers.dart';

class AppUpdateInfo {
  const AppUpdateInfo({
    required this.installedVersion,
    required this.latestVersion,
    required this.minSupportedVersion,
    required this.downloadUrl,
    required this.forceUpdate,
    required this.isRequired,
    required this.hasUpdate,
    this.releaseNotes,
  });

  final String installedVersion;
  final String latestVersion;
  final String minSupportedVersion;
  final String downloadUrl;
  final String? releaseNotes;
  final bool forceUpdate;
  final bool isRequired;
  final bool hasUpdate;
}

class AppUpdateService {
  AppUpdateService(this._dioClient);

  final DioClient _dioClient;

  /// Compares two semantic versions like "1.2.3" and returns:
  /// < 0 if [a] < [b], 0 if equal, > 0 if [a] > [b].
  static int compareVersions(String a, String b) {
    final cleanA = a.split('+').first.split('-').first.trim();
    final cleanB = b.split('+').first.split('-').first.trim();

    final partsA = cleanA.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final partsB = cleanB.split('.').map((e) => int.tryParse(e) ?? 0).toList();

    final maxLen =
        partsA.length > partsB.length ? partsA.length : partsB.length;

    for (var i = 0; i < maxLen; i++) {
      final numA = i < partsA.length ? partsA[i] : 0;
      final numB = i < partsB.length ? partsB[i] : 0;
      if (numA != numB) {
        return numA.compareTo(numB);
      }
    }
    return 0;
  }

  /// Queries backend for the active Android release metadata.
  /// Returns null cleanly if offline or if no active release exists.
  Future<AppUpdateInfo?> checkForUpdate() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final installedVersion = packageInfo.version;

      final response = await _dioClient.get(
        ApiEndpoints.appVersion,
        queryParameters: const {'platform': 'android'},
      );

      final body = response.data;
      if (body is! Map<String, dynamic>) return null;
      final data = body['data'];
      if (data is! Map<String, dynamic>) return null;

      final latestVersion = (data['latest_version'] as String?)?.trim() ?? '';
      final minSupported =
          (data['min_supported_version'] as String?)?.trim() ?? '';
      final downloadUrl = (data['download_url'] as String?)?.trim() ?? '';
      final releaseNotes = (data['release_notes'] as String?)?.trim();
      final forceUpdateFlag = data['force_update'] == true;
      final isActive = data['is_active'] != false;

      if (!isActive || latestVersion.isEmpty || downloadUrl.isEmpty) {
        return null;
      }

      final belowMin = minSupported.isNotEmpty &&
          compareVersions(installedVersion, minSupported) < 0;
      final belowLatest = compareVersions(installedVersion, latestVersion) < 0;

      final isRequired = (belowMin || (forceUpdateFlag && belowLatest));
      final hasUpdate = belowLatest || belowMin;

      if (!hasUpdate) return null;

      return AppUpdateInfo(
        installedVersion: installedVersion,
        latestVersion: latestVersion,
        minSupportedVersion: minSupported.isEmpty ? installedVersion : minSupported,
        downloadUrl: downloadUrl,
        releaseNotes: releaseNotes,
        forceUpdate: forceUpdateFlag,
        isRequired: isRequired,
        hasUpdate: true,
      );
    } catch (_) {
      return null;
    }
  }

  /// Downloads the APK to temporary directory with progress callbacks
  /// and launches Android's package installer via OpenFilex.
  Future<void> downloadAndInstallApk({
    required String url,
    required void Function(int received, int total) onProgress,
    CancelToken? cancelToken,
  }) async {
    final tempDir = await getTemporaryDirectory();
    final apkPath = '${tempDir.path}/geoplus-update.apk';

    // Standalone Dio avoids appending API baseUrl or private Authorization tokens to external APK hosts.
    final downloadDio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(minutes: 5),
        followRedirects: true,
        maxRedirects: 5,
      ),
    );

    await downloadDio.download(
      url,
      apkPath,
      cancelToken: cancelToken,
      onReceiveProgress: onProgress,
    );

    final result = await OpenFilex.open(
      apkPath,
      type: 'application/vnd.android.package-archive',
    );

    if (result.type != ResultType.done) {
      throw Exception(
        result.message.isNotEmpty
            ? result.message
            : 'Unable to open APK installer.',
      );
    }
  }
}

final appUpdateServiceProvider = Provider<AppUpdateService>((ref) {
  return AppUpdateService(ref.watch(dioClientProvider));
});
