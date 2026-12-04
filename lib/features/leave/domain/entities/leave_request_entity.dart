class LeaveRequestEntity {
  const LeaveRequestEntity({
    required this.uuid,
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.status,
    this.createdAt,
  });

  final String uuid;
  final String leaveType;
  final String startDate;
  final String endDate;
  final String reason;
  final String status;
  final DateTime? createdAt;
}
