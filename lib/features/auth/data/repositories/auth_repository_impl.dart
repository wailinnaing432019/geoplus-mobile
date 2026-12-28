import 'dart:convert';
import '../../../../core/error/either.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/security/device_info_service.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.storageService,
    required this.deviceInfoService,
  });

  final AuthRemoteDataSource remoteDataSource;
  final SecureStorageService storageService;
  final DeviceInfoService deviceInfoService;

  @override
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  }) async {
    try {
      final deviceId = await deviceInfoService.getDeviceId();
      final result = await remoteDataSource.login(
        email: email,
        password: password,
        deviceId: deviceId,
      );

      await storageService.saveToken(result.token);
      await storageService.saveUserJson(jsonEncode(result.user.toJson()));

      return Right(result.user);
    } on ApiException catch (e) {
      return Left(e.toFailure());
    } catch (_) {
      return const Left(ServerFailure('Unable to complete authentication request. Please try again.'));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await remoteDataSource.logout();
    } on ApiException {
      // Clear local session even if token was already invalidated server-side
    } finally {
      await storageService.clearAuthSession();
    }
    return const Right(null);
  }

  @override
  Future<Either<Failure, UserEntity>> fetchMe() async {
    try {
      final user = await remoteDataSource.fetchMe();
      await storageService.saveUserJson(jsonEncode(user.toJson()));
      return Right(user);
    } on ApiException catch (e) {
      return Left(e.toFailure());
    } catch (_) {
      return const Left(ServerFailure('Unable to complete authentication request. Please try again.'));
    }
  }

  @override
  Future<UserEntity?> restoreCachedSession() async {
    final token = await storageService.getToken();
    if (token == null || token.isEmpty) {
      return null;
    }

    final rawUser = await storageService.getUserJson();
    if (rawUser == null || rawUser.isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(rawUser) as Map<String, dynamic>;
      return UserModel.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Either<Failure, String>> forgotPassword({required String email}) async {
    try {
      final msg = await remoteDataSource.forgotPassword(email: email);
      return Right(msg);
    } on ApiException catch (e) {
      return Left(e.toFailure());
    } catch (_) {
      return const Left(ServerFailure('Unable to complete authentication request. Please try again.'));
    }
  }

  @override
  Future<Either<Failure, String>> resetPassword({
    required String email,
    required String code,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final msg = await remoteDataSource.resetPassword(
        email: email,
        code: code,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      return Right(msg);
    } on ApiException catch (e) {
      return Left(e.toFailure());
    } catch (_) {
      return const Left(ServerFailure('Unable to complete authentication request. Please try again.'));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> updatePushPreferences({
    String? fcmToken,
    bool? pushAlertsEnabled,
  }) async {
    try {
      final user = await remoteDataSource.updatePushPreferences(
        fcmToken: fcmToken,
        pushAlertsEnabled: pushAlertsEnabled,
      );
      await storageService.saveUserJson(jsonEncode(user.toJson()));
      return Right(user);
    } on ApiException catch (e) {
      return Left(e.toFailure());
    } catch (_) {
      return const Left(ServerFailure('Unable to complete authentication request. Please try again.'));
    }
  }
}
