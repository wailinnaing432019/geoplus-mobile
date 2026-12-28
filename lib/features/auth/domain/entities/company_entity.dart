class CompanyEntity {
  const CompanyEntity({
    required this.uuid,
    required this.name,
    required this.email,
    required this.status,
    this.logoUrl,
    this.trialEndsAt,
    this.payrollCycleStartDay = 1,
    this.planFeatures = const {},
  });

  final String uuid;
  final String name;
  final String email;
  final String status;
  final String? logoUrl;
  final DateTime? trialEndsAt;
  final int payrollCycleStartDay;
  final Map<String, bool> planFeatures;

  bool hasFeature(String key, {bool fallback = false}) {
    return planFeatures[key] ?? fallback;
  }
}
