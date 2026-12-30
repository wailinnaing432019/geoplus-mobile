import '../../domain/entities/company_entity.dart';

class CompanyModel extends CompanyEntity {
  const CompanyModel({
    required super.uuid,
    required super.name,
    required super.email,
    required super.status,
    super.logoUrl,
    super.trialEndsAt,
    super.payrollCycleStartDay = 1,
    super.planFeatures = const {},
    super.onboardingFields = const {},
    super.onboardingMandatoryBeforeCheckin = false,
  });

  factory CompanyModel.fromJson(Map<String, dynamic> json) {
    final rawFeatures = json['plan_features'];
    final parsedFeatures = <String, bool>{};
    if (rawFeatures is Map<String, dynamic>) {
      for (final entry in rawFeatures.entries) {
        if (entry.value is bool) {
          parsedFeatures[entry.key] = entry.value as bool;
        }
      }
    }

    final rawOnboarding = json['onboarding_fields'];
    final parsedOnboarding = <String, String>{};
    if (rawOnboarding is Map<String, dynamic>) {
      for (final entry in rawOnboarding.entries) {
        if (entry.value != null) {
          parsedOnboarding[entry.key] = entry.value.toString();
        }
      }
    }

    return CompanyModel(
      uuid: (json['uuid'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      status: (json['status'] as String?) ?? 'trial',
      logoUrl: json['logo_url'] as String?,
      trialEndsAt: json['trial_ends_at'] is String
          ? DateTime.tryParse(json['trial_ends_at'] as String)
          : null,
      payrollCycleStartDay:
          (json['payroll_cycle_start_day'] as num?)?.toInt() ?? 1,
      planFeatures: parsedFeatures,
      onboardingFields: parsedOnboarding,
      onboardingMandatoryBeforeCheckin:
          (json['onboarding_mandatory_before_checkin'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'name': name,
      'email': email,
      'status': status,
      'logo_url': logoUrl,
      'trial_ends_at': trialEndsAt?.toIso8601String(),
      'payroll_cycle_start_day': payrollCycleStartDay,
      'plan_features': planFeatures,
      'onboarding_fields': onboardingFields,
      'onboarding_mandatory_before_checkin': onboardingMandatoryBeforeCheckin,
    };
  }
}
