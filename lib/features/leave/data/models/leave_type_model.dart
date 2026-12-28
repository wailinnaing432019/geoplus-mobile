import '../../domain/entities/leave_request_entity.dart';

class LeaveTypeModel extends LeaveTypeEntity {
  const LeaveTypeModel({
    required super.uuid,
    required super.name,
    required super.code,
    required super.defaultDays,
    required super.isPaid,
    required super.isActive,
  });

  factory LeaveTypeModel.fromJson(Map<String, dynamic> json) {
    return LeaveTypeModel(
      uuid: (json['uuid'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      code: (json['code'] as String?) ?? '',
      defaultDays: (json['default_days'] as num?)?.toInt() ?? 0,
      isPaid: (json['is_paid'] as bool?) ?? true,
      isActive: (json['is_active'] as bool?) ?? true,
    );
  }
}
