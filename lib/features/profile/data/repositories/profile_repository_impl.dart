import '../../../../core/error/either.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/api_exception.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/entities/profile_summary_entity.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_datasource.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(this._remoteDataSource);

  final ProfileRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, ProfileSummaryEntity>> getProfileSummary() async {
    try {
      final (user, deviceId) =
          await _remoteDataSource.fetchProfileAndDeviceId();
      return Right(
        ProfileSummaryEntity(user: user, hardwareDeviceId: deviceId),
      );
    } on ApiException catch (e) {
      return Left(e.toFailure());
    } catch (_) {
      return const Left(ServerFailure('Unable to load profile details. Please try again.'));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> updateProfile({
    required String name,
    String? phone,
    String? avatarPath,
  }) async {
    try {
      final updated = await _remoteDataSource.updateProfile(
        name: name,
        phone: phone,
        avatarPath: avatarPath,
      );
      return Right(updated);
    } on ApiException catch (e) {
      return Left(e.toFailure());
    } catch (_) {
      return const Left(ServerFailure('Unable to update profile. Please try again.'));
    }
  }

  @override
  Future<Either<Failure, void>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    try {
      await _remoteDataSource.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
        newPasswordConfirmation: newPasswordConfirmation,
      );
      return const Right(null);
    } on ApiException catch (e) {
      return Left(e.toFailure());
    } catch (_) {
      return const Left(ServerFailure('Unable to change password. Please try again.'));
    }
  }
}
