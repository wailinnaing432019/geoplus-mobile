import '../../../auth/data/models/branch_model.dart';
import '../../domain/entities/attendance_entity.dart';

class AttendanceModel extends AttendanceEntity {
  const AttendanceModel({
    required super.uuid,
    required super.date,
    required super.checkInTime,
    required super.checkInLat,
    required super.checkInLng,
    required super.status,
    required super.lateMinutes,
    required super.workMinutes,
    required super.isFieldWork,
    super.checkInPhotoUrl,
    super.checkOutTime,
    super.checkOutLat,
    super.checkOutLng,
    BranchModel? super.branch,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      uuid: (json['uuid'] as String?) ?? '',
      date: (json['date'] as String?) ?? '',
      checkInTime: DateTime.tryParse((json['check_in_time'] as String?) ?? '') ??
          DateTime.now(),
      checkInLat: (json['check_in_lat'] as num?)?.toDouble() ?? 0.0,
      checkInLng: (json['check_in_lng'] as num?)?.toDouble() ?? 0.0,
      checkInPhotoUrl: json['check_in_photo_url'] as String?,
      checkOutTime: json['check_out_time'] is String
          ? DateTime.tryParse(json['check_out_time'] as String)
          : null,
      checkOutLat: (json['check_out_lat'] as num?)?.toDouble(),
      checkOutLng: (json['check_out_lng'] as num?)?.toDouble(),
      status: (json['status'] as String?) ?? 'present',
      lateMinutes: (json['late_minutes'] as num?)?.toInt() ?? 0,
      workMinutes: (json['work_minutes'] as num?)?.toInt() ?? 0,
      isFieldWork: (json['is_field_work'] as bool?) ?? false,
      branch: json['branch'] is Map<String, dynamic>
          ? BranchModel.fromJson(json['branch'] as Map<String, dynamic>)
          : null,
    );
  }
}
