class BranchEntity {
  const BranchEntity({
    required this.uuid,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
    this.address,
    this.wifiBssid,
    this.requireWifiBssid = false,
    this.kioskQrEnabled = true,
  });

  final String uuid;
  final String name;
  final String? address;
  final double latitude;
  final double longitude;
  final int radiusMeters;
  final String? wifiBssid;
  final bool requireWifiBssid;
  final bool kioskQrEnabled;
}
