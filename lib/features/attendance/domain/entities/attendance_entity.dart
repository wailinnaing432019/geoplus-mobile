import '../../../auth/domain/entities/branch_entity.dart';

class AttendanceEntity {
  const AttendanceEntity({
    required this.uuid,
    required this.date,
    required this.checkInTime,
    required this.checkInLat,
    required this.checkInLng,
    required this.status,
    required this.lateMinutes,
    required this.workMinutes,
    required this.isFieldWork,
    this.fieldWorkRemark,
    this.selfieStatus = 'unreviewed',
    this.auditNote,
    this.checkInPhotoUrl,
    this.checkOutTime,
    this.checkOutLat,
    this.checkOutLng,
    this.branch,
  });

  final String uuid;
  final String date;
  final DateTime checkInTime;
  final double checkInLat;
  final double checkInLng;
  final String? checkInPhotoUrl;
  final DateTime? checkOutTime;
  final double? checkOutLat;
  final double? checkOutLng;
  final String status;
  final int lateMinutes;
  final int workMinutes;
  final bool isFieldWork;
  final String? fieldWorkRemark;
  final String selfieStatus;
  final String? auditNote;
  final BranchEntity? branch;

  bool get hasCheckedOut => checkOutTime != null;
}

class AttendanceCalendarDayEntity {
  const AttendanceCalendarDayEntity({
    required this.date,
    required this.status,
    required this.rawStatus,
    this.checkInTime,
    this.checkOutTime,
    this.workMinutes = 0,
    this.workHours = 0.0,
    this.lateMinutes = 0,
    this.isFieldWork = false,
    this.fieldWorkRemark,
    this.selfieStatus = 'unreviewed',
    this.auditNote,
    this.checkInPhotoUrl,
    this.leaveType,
    this.holidayTitle,
  });

  final String date;
  final String status;
  final String rawStatus;
  final String? checkInTime;
  final String? checkOutTime;
  final int workMinutes;
  final double workHours;
  final int lateMinutes;
  final bool isFieldWork;
  final String? fieldWorkRemark;
  final String selfieStatus;
  final String? auditNote;
  final String? checkInPhotoUrl;
  final String? leaveType;
  final String? holidayTitle;
}

class AttendanceCalendarPayload {
  const AttendanceCalendarPayload({
    required this.month,
    required this.periodLabel,
    required this.today,
    required this.presentDays,
    required this.lateDays,
    required this.halfDays,
    required this.leaveDays,
    required this.holidayOffDays,
    required this.absentDays,
    required this.totalWorkHours,
    required this.days,
    required this.records,
  });

  final String month;
  final String periodLabel;
  final String today;
  final int presentDays;
  final int lateDays;
  final int halfDays;
  final int leaveDays;
  final int holidayOffDays;
  final int absentDays;
  final double totalWorkHours;
  final List<AttendanceCalendarDayEntity> days;
  final List<AttendanceEntity> records;
}
