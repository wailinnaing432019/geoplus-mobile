class OvertimeRequestEntity {
  const OvertimeRequestEntity({
    required this.uuid,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.hours,
    required this.reason,
    required this.status,
    this.rejectionNote,
  });

  final String uuid;
  final String date;
  final String startTime;
  final String endTime;
  final double hours;
  final String reason;
  final String status;
  final String? rejectionNote;
}

class AttendanceAdjustmentEntity {
  const AttendanceAdjustmentEntity({
    required this.uuid,
    required this.date,
    required this.reason,
    required this.status,
    this.requestedCheckIn,
    this.requestedCheckOut,
    this.rejectionNote,
  });

  final String uuid;
  final String date;
  final String? requestedCheckIn;
  final String? requestedCheckOut;
  final String reason;
  final String status;
  final String? rejectionNote;
}
