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
  final BranchEntity? branch;

  bool get hasCheckedOut => checkOutTime != null;
}
