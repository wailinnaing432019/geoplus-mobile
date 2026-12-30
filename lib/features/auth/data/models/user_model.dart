import '../../domain/entities/user_entity.dart';
import 'branch_model.dart';
import 'company_model.dart';
import 'shift_model.dart';

class CustomLeaveBalanceModel extends CustomLeaveBalanceEntity {
  const CustomLeaveBalanceModel({
    required super.uuid,
    required super.code,
    required super.name,
    required super.isPaid,
    required super.quota,
    required super.used,
    required super.remaining,
  });

  factory CustomLeaveBalanceModel.fromJson(Map<String, dynamic> json) {
    return CustomLeaveBalanceModel(
      uuid: (json['uuid'] as String?) ?? '',
      code: (json['code'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      isPaid: (json['is_paid'] as bool?) ?? true,
      quota: (json['quota'] as num?)?.toInt() ?? 0,
      used: (json['used'] as num?)?.toInt() ?? 0,
      remaining: (json['remaining'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'code': code,
      'name': name,
      'is_paid': isPaid,
      'quota': quota,
      'used': used,
      'remaining': remaining,
    };
  }
}

class LeaveBalanceModel extends LeaveBalanceEntity {
  const LeaveBalanceModel({
    required super.year,
    required super.casualQuota,
    required super.casualUsed,
    required super.casualRemaining,
    required super.medicalQuota,
    required super.medicalUsed,
    required super.medicalRemaining,
    required super.unpaidUsed,
    super.customBalances = const [],
  });

  factory LeaveBalanceModel.fromJson(Map<String, dynamic> json) {
    final rawCustom = json['custom_balances'];
    final customBalances = rawCustom is List
        ? rawCustom
            .whereType<Map<String, dynamic>>()
            .map(CustomLeaveBalanceModel.fromJson)
            .toList()
        : const <CustomLeaveBalanceModel>[];

    return LeaveBalanceModel(
      year: (json['year'] as num?)?.toInt() ?? DateTime.now().year,
      casualQuota: (json['casual_leave_quota'] as num?)?.toInt() ?? 10,
      casualUsed: (json['casual_leave_used'] as num?)?.toInt() ?? 0,
      casualRemaining: (json['casual_leave_remaining'] as num?)?.toInt() ?? 10,
      medicalQuota: (json['medical_leave_quota'] as num?)?.toInt() ?? 6,
      medicalUsed: (json['medical_leave_used'] as num?)?.toInt() ?? 0,
      medicalRemaining: (json['medical_leave_remaining'] as num?)?.toInt() ?? 6,
      unpaidUsed: (json['unpaid_leave_used'] as num?)?.toInt() ?? 0,
      customBalances: customBalances,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'year': year,
      'casual_leave_quota': casualQuota,
      'casual_leave_used': casualUsed,
      'casual_leave_remaining': casualRemaining,
      'medical_leave_quota': medicalQuota,
      'medical_leave_used': medicalUsed,
      'medical_leave_remaining': medicalRemaining,
      'unpaid_leave_used': unpaidUsed,
      'custom_balances': customBalances
          .whereType<CustomLeaveBalanceModel>()
          .map((e) => e.toJson())
          .toList(),
    };
  }
}

class TodayScheduleModel extends TodayScheduleEntity {
  const TodayScheduleModel({
    required super.date,
    required super.status,
    required super.isWorkingDay,
    required super.hasOverride,
    required super.label,
    super.overrideType,
    super.overrideNote,
    super.startTime,
    super.endTime,
    BranchModel? super.effectiveBranch,
    super.branchOverridden = false,
  });

  factory TodayScheduleModel.fromJson(Map<String, dynamic> json) {
    return TodayScheduleModel(
      date: (json['date'] as String?) ?? '',
      status: (json['status'] as String?) ?? 'scheduled',
      isWorkingDay: (json['is_working_day'] as bool?) ?? true,
      hasOverride: (json['has_override'] as bool?) ?? false,
      overrideType: json['override_type'] as String?,
      overrideNote: json['override_note'] as String?,
      label: (json['label'] as String?) ?? 'Standard Shift',
      startTime: json['start_time'] as String?,
      endTime: json['end_time'] as String?,
      effectiveBranch: json['effective_branch'] is Map<String, dynamic>
          ? BranchModel.fromJson(json['effective_branch'] as Map<String, dynamic>)
          : null,
      branchOverridden: (json['branch_overridden'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'status': status,
      'is_working_day': isWorkingDay,
      'has_override': hasOverride,
      'override_type': overrideType,
      'override_note': overrideNote,
      'label': label,
      'start_time': startTime,
      'end_time': endTime,
      'effective_branch': effectiveBranch is BranchModel
          ? (effectiveBranch as BranchModel).toJson()
          : null,
      'branch_overridden': branchOverridden,
    };
  }
}

class UserModel extends UserEntity {
  const UserModel({
    required super.uuid,
    required super.name,
    required super.email,
    required super.role,
    required super.isActive,
    super.employeeCode,
    super.department,
    super.position,
    super.phone,
    super.nrcNumber,
    super.profileCompletedAt,
    super.avatarUrl,
    super.deviceId,
    super.joinedAt,
    super.resignedAt,
    super.employmentType,
    super.pushAlertsEnabled = true,
    super.managedDepartments = const [],
    super.casualLeaveQuota,
    super.medicalLeaveQuota,
    LeaveBalanceModel? super.leaveBalances,
    TodayScheduleModel? super.todaySchedule,
    CompanyModel? super.company,
    BranchModel? super.branch,
    ShiftModel? super.shift,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uuid: (json['uuid'] as String?) ?? '',
      employeeCode: json['employee_code'] as String?,
      department: json['department'] as String?,
      position: json['position'] as String?,
      name: (json['name'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      phone: json['phone'] as String?,
      nrcNumber: json['nrc_number'] as String?,
      profileCompletedAt: json['profile_completed_at'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      role: (json['role'] as String?) ?? 'employee',
      deviceId: json['device_id'] as String?,
      isActive: (json['is_active'] as bool?) ?? true,
      joinedAt: json['joined_at'] as String?,
      resignedAt: json['resigned_at'] as String?,
      employmentType: json['employment_type'] as String?,
      pushAlertsEnabled: (json['push_alerts_enabled'] as bool?) ?? true,
      managedDepartments: (json['managed_departments'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      casualLeaveQuota: (json['casual_leave_quota'] as num?)?.toInt() ?? 10,
      medicalLeaveQuota: (json['medical_leave_quota'] as num?)?.toInt() ?? 6,
      leaveBalances: json['leave_balances'] is Map<String, dynamic>
          ? LeaveBalanceModel.fromJson(
              json['leave_balances'] as Map<String, dynamic>,
            )
          : null,
      todaySchedule: json['today_schedule'] is Map<String, dynamic>
          ? TodayScheduleModel.fromJson(
              json['today_schedule'] as Map<String, dynamic>,
            )
          : null,
      company: json['company'] is Map<String, dynamic>
          ? CompanyModel.fromJson(json['company'] as Map<String, dynamic>)
          : null,
      branch: json['branch'] is Map<String, dynamic>
          ? BranchModel.fromJson(json['branch'] as Map<String, dynamic>)
          : null,
      shift: json['shift'] is Map<String, dynamic>
          ? ShiftModel.fromJson(json['shift'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'employee_code': employeeCode,
      'department': department,
      'position': position,
      'name': name,
      'email': email,
      'phone': phone,
      'nrc_number': nrcNumber,
      'profile_completed_at': profileCompletedAt,
      'avatar_url': avatarUrl,
      'role': role,
      'device_id': deviceId,
      'is_active': isActive,
      'joined_at': joinedAt,
      'resigned_at': resignedAt,
      'employment_type': employmentType,
      'push_alerts_enabled': pushAlertsEnabled,
      'managed_departments': managedDepartments,
      'casual_leave_quota': casualLeaveQuota,
      'medical_leave_quota': medicalLeaveQuota,
      'leave_balances': leaveBalances is LeaveBalanceModel
          ? (leaveBalances as LeaveBalanceModel).toJson()
          : null,
      'today_schedule': todaySchedule is TodayScheduleModel
          ? (todaySchedule as TodayScheduleModel).toJson()
          : null,
      'company': company is CompanyModel ? (company as CompanyModel).toJson() : null,
      'branch': branch is BranchModel ? (branch as BranchModel).toJson() : null,
      'shift': shift is ShiftModel ? (shift as ShiftModel).toJson() : null,
    };
  }
}
