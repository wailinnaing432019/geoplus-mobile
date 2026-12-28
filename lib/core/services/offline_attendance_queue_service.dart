import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class QueuedCheckIn {
  const QueuedCheckIn({
    required this.latitude,
    required this.longitude,
    required this.isMocked,
    required this.isFieldWork,
    required this.queuedAtIso,
    this.fieldWorkRemark,
    this.wifiBssid,
    this.photoPath,
  });

  final double latitude;
  final double longitude;
  final bool isMocked;
  final bool isFieldWork;
  final String queuedAtIso;
  final String? fieldWorkRemark;
  final String? wifiBssid;
  final String? photoPath;

  Map<String, dynamic> toJson() => {
        'latitude': latitude,
        'longitude': longitude,
        'is_mocked': isMocked,
        'is_field_work': isFieldWork,
        'queued_at_iso': queuedAtIso,
        'field_work_remark': fieldWorkRemark,
        'wifi_bssid': wifiBssid,
        'photo_path': photoPath,
      };

  factory QueuedCheckIn.fromJson(Map<String, dynamic> json) => QueuedCheckIn(
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        isMocked: json['is_mocked'] as bool? ?? false,
        isFieldWork: json['is_field_work'] as bool? ?? false,
        queuedAtIso: json['queued_at_iso'] as String? ?? '',
        fieldWorkRemark: json['field_work_remark'] as String?,
        wifiBssid: json['wifi_bssid'] as String?,
        photoPath: json['photo_path'] as String?,
      );
}

class OfflineAttendanceQueueService {
  static const _queueFileName = 'pending_attendance_checkin.json';

  Future<File> _queueFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_queueFileName');
  }

  Future<QueuedCheckIn?> loadPending() async {
    try {
      final file = await _queueFile();
      if (!await file.exists()) return null;
      final raw = await file.readAsString();
      if (raw.trim().isEmpty) return null;
      return QueuedCheckIn.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> savePending({
    required double latitude,
    required double longitude,
    required bool isMocked,
    required bool isFieldWork,
    String? fieldWorkRemark,
    String? wifiBssid,
    String? photoPath,
  }) async {
    final dir = await getApplicationDocumentsDirectory();
    String? persistedPhotoPath;

    if (photoPath != null && photoPath.isNotEmpty) {
      final src = File(photoPath);
      if (await src.exists()) {
        final dest = File('${dir.path}/offline_checkin_selfie.jpg');
        await src.copy(dest.path);
        persistedPhotoPath = dest.path;
      }
    }

    final item = QueuedCheckIn(
      latitude: latitude,
      longitude: longitude,
      isMocked: isMocked,
      isFieldWork: isFieldWork,
      queuedAtIso: DateTime.now().toIso8601String(),
      fieldWorkRemark: fieldWorkRemark,
      wifiBssid: wifiBssid,
      photoPath: persistedPhotoPath,
    );

    final file = await _queueFile();
    await file.writeAsString(jsonEncode(item.toJson()));
  }

  Future<void> clearPending() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = await _queueFile();
      if (await file.exists()) {
        await file.delete();
      }
      final selfie = File('${dir.path}/offline_checkin_selfie.jpg');
      if (await selfie.exists()) {
        await selfie.delete();
      }
    } catch (_) {
      // Ignore cleanup errors
    }
  }
}
