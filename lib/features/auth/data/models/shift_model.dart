import '../../domain/entities/shift_entity.dart';

class ShiftModel extends ShiftEntity {
  const ShiftModel({
    required super.uuid,
    required super.name,
    required super.startTime,
    required super.endTime,
    required super.gracePeriodMinutes,
    super.offDays = const [],
    super.weeklySchedule,
  });

  factory ShiftModel.fromJson(Map<String, dynamic> json) {
    final rawOffDays = json['off_days'];
    final offDays = rawOffDays is List
        ? rawOffDays.whereType<String>().toList()
        : const <String>[];
    final rawWeekly = json['weekly_schedule'];
    final weeklySchedule = rawWeekly is Map<String, dynamic>
        ? rawWeekly
        : (rawWeekly is Map ? Map<String, dynamic>.from(rawWeekly) : null);

    return ShiftModel(
      uuid: (json['uuid'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      startTime: (json['start_time'] as String?) ?? '09:00:00',
      endTime: (json['end_time'] as String?) ?? '17:00:00',
      gracePeriodMinutes: (json['grace_period_minutes'] as num?)?.toInt() ?? 15,
      offDays: offDays,
      weeklySchedule: weeklySchedule,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'name': name,
      'start_time': startTime,
      'end_time': endTime,
      'grace_period_minutes': gracePeriodMinutes,
      'off_days': offDays,
      'weekly_schedule': weeklySchedule,
    };
  }
}
