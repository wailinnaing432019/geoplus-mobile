class ShiftEntity {
  const ShiftEntity({
    required this.uuid,
    required this.name,
    required this.startTime,
    required this.endTime,
    required this.gracePeriodMinutes,
    this.offDays = const [],
    this.weeklySchedule,
  });

  final String uuid;
  final String name;
  final String startTime;
  final String endTime;
  final int gracePeriodMinutes;
  final List<String> offDays;
  final Map<String, dynamic>? weeklySchedule;
}
