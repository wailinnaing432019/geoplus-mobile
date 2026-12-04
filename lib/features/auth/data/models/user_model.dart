import '../../domain/entities/user_entity.dart';
import 'branch_model.dart';
import 'company_model.dart';
import 'shift_model.dart';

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
  });

  factory LeaveBalanceModel.fromJson(Map<String, dynamic> json) {
    return LeaveBalanceModel(
      year: (json['year'] as num?)?.toInt() ?? DateTime.now().year,
      casualQuota: (json['casual_leave_quota'] as num?)?.toInt() ?? 10,
      casualUsed: (json['casual_leave_used'] as num?)?.toInt() ?? 0,
      casualRemaining: (json['casual_leave_remaining'] as num?)?.toInt() ?? 10,
      medicalQuota: (json['medical_leave_quota'] as num?)?.toInt() ?? 6,
      medicalUsed: (json['medical_leave_used'] as num?)?.toInt() ?? 0,
      medicalRemaining: (json['medical_leave_remaining'] as num?)?.toInt() ?? 6,
      unpaidUsed: (json['unpaid_leave_used'] as num?)?.toInt() ?? 0,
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
    super.phone,
    super.avatarUrl,
    super.deviceId,
    super.casualLeaveQuota,
    super.medicalLeaveQuota,
    LeaveBalanceModel? super.leaveBalances,
    CompanyModel? super.company,
    BranchModel? super.branch,
    ShiftModel? super.shift,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uuid: (json['uuid'] as String?) ?? '',
      employeeCode: json['employee_code'] as String?,
      department: json['department'] as String?,
      name: (json['name'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      phone: json['phone'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      role: (json['role'] as String?) ?? 'employee',
      deviceId: json['device_id'] as String?,
      isActive: (json['is_active'] as bool?) ?? true,
      casualLeaveQuota: (json['casual_leave_quota'] as num?)?.toInt() ?? 10,
      medicalLeaveQuota: (json['medical_leave_quota'] as num?)?.toInt() ?? 6,
      leaveBalances: json['leave_balances'] is Map<String, dynamic>
          ? LeaveBalanceModel.fromJson(
              json['leave_balances'] as Map<String, dynamic>,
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
      'name': name,
      'email': email,
      'phone': phone,
      'avatar_url': avatarUrl,
      'role': role,
      'device_id': deviceId,
      'is_active': isActive,
      'casual_leave_quota': casualLeaveQuota,
      'medical_leave_quota': medicalLeaveQuota,
      'leave_balances': leaveBalances is LeaveBalanceModel
          ? (leaveBalances as LeaveBalanceModel).toJson()
          : null,
      'company': company is CompanyModel ? (company as CompanyModel).toJson() : null,
      'branch': branch is BranchModel ? (branch as BranchModel).toJson() : null,
      'shift': shift is ShiftModel ? (shift as ShiftModel).toJson() : null,
    };
  }
}
