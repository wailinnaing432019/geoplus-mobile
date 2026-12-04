import '../../domain/entities/company_entity.dart';

class CompanyModel extends CompanyEntity {
  const CompanyModel({
    required super.uuid,
    required super.name,
    required super.email,
    required super.status,
    super.trialEndsAt,
  });

  factory CompanyModel.fromJson(Map<String, dynamic> json) {
    return CompanyModel(
      uuid: (json['uuid'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      status: (json['status'] as String?) ?? 'trial',
      trialEndsAt: json['trial_ends_at'] is String
          ? DateTime.tryParse(json['trial_ends_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'name': name,
      'email': email,
      'status': status,
      'trial_ends_at': trialEndsAt?.toIso8601String(),
    };
  }
}
