import 'branch_entity.dart';
import 'company_entity.dart';
import 'shift_entity.dart';

class CustomLeaveBalanceEntity {
  const CustomLeaveBalanceEntity({
    required this.uuid,
    required this.code,
    required this.name,
    required this.isPaid,
    required this.quota,
    required this.used,
    required this.remaining,
  });

  final String uuid;
  final String code;
  final String name;
  final bool isPaid;
  final int quota;
  final int used;
  final int remaining;
}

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
    this.customBalances = const [],
  });

  final int year;
  final int casualQuota;
  final int casualUsed;
  final int casualRemaining;
  final int medicalQuota;
  final int medicalUsed;
  final int medicalRemaining;
  final int unpaidUsed;
  final List<CustomLeaveBalanceEntity> customBalances;
}

class TodayScheduleEntity {
  const TodayScheduleEntity({
    required this.date,
    required this.status,
    required this.isWorkingDay,
    required this.hasOverride,
    required this.label,
    this.overrideType,
    this.overrideNote,
    this.startTime,
    this.endTime,
    this.effectiveBranch,
    this.branchOverridden = false,
  });

  final String date;
  final String status;
  final bool isWorkingDay;
  final bool hasOverride;
  final String? overrideType;
  final String? overrideNote;
  final String label;
  final String? startTime;
  final String? endTime;
  final BranchEntity? effectiveBranch;
  final bool branchOverridden;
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
    this.position,
    this.phone,
    this.nrcNumber,
    this.profileCompletedAt,
    this.avatarUrl,
    this.deviceId,
    this.joinedAt,
    this.resignedAt,
    this.employmentType,
    this.pushAlertsEnabled = true,
    this.managedDepartments = const [],
    this.casualLeaveQuota = 10,
    this.medicalLeaveQuota = 6,
    this.leaveBalances,
    this.todaySchedule,
    this.company,
    this.branch,
    this.shift,
  });

  final String uuid;
  final String? employeeCode;
  final String? department;
  final String? position;
  final String name;
  final String email;
  final String? phone;
  final String? nrcNumber;
  final String? profileCompletedAt;
  final String? avatarUrl;
  final String role;
  final String? deviceId;
  final bool isActive;
  final String? joinedAt;
  final String? resignedAt;
  final String? employmentType;
  final bool pushAlertsEnabled;
  final List<String> managedDepartments;
  final int casualLeaveQuota;
  final int medicalLeaveQuota;
  final LeaveBalanceEntity? leaveBalances;
  final TodayScheduleEntity? todaySchedule;
  final CompanyEntity? company;
  final BranchEntity? branch;
  final ShiftEntity? shift;

  bool get isManager => role == 'manager' || role == 'company_admin';

  bool get needsOnboarding =>
      profileCompletedAt == null &&
      (company?.onboardingFields.values.any((v) => v != 'hidden') ?? false);

  BranchEntity? get activeBranch => todaySchedule?.effectiveBranch ?? branch;
}
