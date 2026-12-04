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
    } catch (e) {
      return Left(ServerFailure(e.toString()));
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
    } catch (e) {
      return Left(ServerFailure(e.toString()));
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
}
