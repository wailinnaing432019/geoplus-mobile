import '../../../../core/error/either.dart';
import '../../../../core/error/failures.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../entities/profile_summary_entity.dart';

abstract interface class ProfileRepository {
  Future<Either<Failure, ProfileSummaryEntity>> getProfileSummary();

  Future<Either<Failure, UserEntity>> updateProfile({
    required String name,
    String? phone,
    String? avatarPath,
  });

  Future<Either<Failure, void>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  });
}
