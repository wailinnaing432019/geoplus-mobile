import 'branch_entity.dart';
import 'company_entity.dart';
import 'shift_entity.dart';

class LeaveBalanceEntity {
  const LeaveBalanceEntity({
    required this.year,
    required this.casualQuota,
    required this.casualUsed,
    required this.casualRemaining,
    required this.medicalQuota,
    required this.medicalUsed,
    required this.medicalRemaining,
    required this.unpaidUsed,
  });

  final int year;
  final int casualQuota;
  final int casualUsed;
  final int casualRemaining;
  final int medicalQuota;
  final int medicalUsed;
  final int medicalRemaining;
  final int unpaidUsed;
}

class UserEntity {
  const UserEntity({
    required this.uuid,
    required this.name,
    required this.email,
    required this.role,
    required this.isActive,
    this.employeeCode,
    this.department,
    this.phone,
    this.avatarUrl,
    this.deviceId,
    this.casualLeaveQuota = 10,
    this.medicalLeaveQuota = 6,
    this.leaveBalances,
    this.company,
    this.branch,
    this.shift,
  });

  final String uuid;
  final String? employeeCode;
  final String? department;
  final String name;
  final String email;
  final String? phone;
  final String? avatarUrl;
  final String role;
  final String? deviceId;
  final bool isActive;
  final int casualLeaveQuota;
  final int medicalLeaveQuota;
  final LeaveBalanceEntity? leaveBalances;
  final CompanyEntity? company;
  final BranchEntity? branch;
  final ShiftEntity? shift;
}
