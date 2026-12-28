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
    super.fieldWorkRemark,
    super.selfieStatus = 'unreviewed',
    super.auditNote,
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
      fieldWorkRemark: json['field_work_remark'] as String?,
      selfieStatus: (json['selfie_status'] as String?) ?? 'unreviewed',
      auditNote: json['audit_note'] as String?,
      branch: json['branch'] is Map<String, dynamic>
          ? BranchModel.fromJson(json['branch'] as Map<String, dynamic>)
          : null,
    );
  }
}

class AttendanceCalendarDayModel extends AttendanceCalendarDayEntity {
  const AttendanceCalendarDayModel({
    required super.date,
    required super.status,
    required super.rawStatus,
    super.checkInTime,
    super.checkOutTime,
    super.workMinutes = 0,
    super.workHours = 0.0,
    super.lateMinutes = 0,
    super.isFieldWork = false,
    super.fieldWorkRemark,
    super.selfieStatus = 'unreviewed',
    super.auditNote,
    super.checkInPhotoUrl,
    super.leaveType,
    super.holidayTitle,
  });

  factory AttendanceCalendarDayModel.fromJson(Map<String, dynamic> json) {
    return AttendanceCalendarDayModel(
      date: (json['date'] as String?) ?? '',
      status: (json['status'] as String?) ?? 'upcoming',
      rawStatus: (json['raw_status'] as String?) ?? 'upcoming',
      checkInTime: json['check_in_time'] as String?,
      checkOutTime: json['check_out_time'] as String?,
      workMinutes: (json['work_minutes'] as num?)?.toInt() ?? 0,
      workHours: (json['work_hours'] as num?)?.toDouble() ?? 0.0,
      lateMinutes: (json['late_minutes'] as num?)?.toInt() ?? 0,
      isFieldWork: (json['is_field_work'] as bool?) ?? false,
      fieldWorkRemark: json['field_work_remark'] as String?,
      selfieStatus: (json['selfie_status'] as String?) ?? 'unreviewed',
      auditNote: json['audit_note'] as String?,
      checkInPhotoUrl: json['check_in_photo_url'] as String?,
      leaveType: json['leave_type'] as String?,
      holidayTitle: json['holiday_title'] as String?,
    );
  }
}
