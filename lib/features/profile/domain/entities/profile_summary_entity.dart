import '../../../auth/domain/entities/user_entity.dart';

class ProfileSummaryEntity {
  const ProfileSummaryEntity({
    required this.user,
    required this.hardwareDeviceId,
  });

  final UserEntity user;
  final String hardwareDeviceId;
}
