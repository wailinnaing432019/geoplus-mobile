import '../../domain/entities/branch_entity.dart';

class BranchModel extends BranchEntity {
  const BranchModel({
    required super.uuid,
    required super.name,
    required super.latitude,
    required super.longitude,
    required super.radiusMeters,
    super.address,
    super.wifiBssid,
  });

  factory BranchModel.fromJson(Map<String, dynamic> json) {
    return BranchModel(
      uuid: (json['uuid'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      address: json['address'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      radiusMeters: (json['radius_meters'] as num?)?.toInt() ?? 100,
      wifiBssid: json['wifi_bssid'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'name': name,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'radius_meters': radiusMeters,
      'wifi_bssid': wifiBssid,
    };
  }
}
