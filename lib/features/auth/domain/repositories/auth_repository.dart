import '../../../../core/error/either.dart';
import '../../../../core/error/failures.dart';
import '../entities/user_entity.dart';

abstract interface class AuthRepository {
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  });

  Future<Either<Failure, void>> logout();

  Future<Either<Failure, UserEntity>> fetchMe();

  Future<UserEntity?> restoreCachedSession();

  Future<Either<Failure, String>> forgotPassword({required String email});

  Future<Either<Failure, String>> resetPassword({
    required String email,
    required String code,
    required String password,
    required String passwordConfirmation,
  });

  Future<Either<Failure, UserEntity>> updatePushPreferences({
    String? fcmToken,
    bool? pushAlertsEnabled,
  });
}
