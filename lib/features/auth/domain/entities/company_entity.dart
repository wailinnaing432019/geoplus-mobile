class CompanyEntity {
  const CompanyEntity({
    required this.uuid,
    required this.name,
    required this.email,
    required this.status,
    this.trialEndsAt,
  });

  final String uuid;
  final String name;
  final String email;
  final String status;
  final DateTime? trialEndsAt;
}
