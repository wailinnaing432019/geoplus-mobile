import '../../../../core/error/either.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/api_exception.dart';
import '../../domain/entities/attendance_entity.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../datasources/attendance_remote_datasource.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  AttendanceRepositoryImpl(this._remoteDataSource);

  final AttendanceRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, AttendanceEntity?>> getTodayAttendance() async {
    try {
      final result = await _remoteDataSource.getTodayAttendance();
      return Right(result);
    } on ApiException catch (e) {
      return Left(e.toFailure());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AttendanceEntity>> checkIn({
    required double latitude,
    required double longitude,
    required bool isMocked,
    required bool isFieldWork,
    String? photoPath,
  }) async {
    try {
      final result = await _remoteDataSource.checkIn(
        latitude: latitude,
        longitude: longitude,
        isMocked: isMocked,
        isFieldWork: isFieldWork,
        photoPath: photoPath,
      );
      return Right(result);
    } on ApiException catch (e) {
      return Left(e.toFailure());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AttendanceEntity>> checkOut({
    required double latitude,
    required double longitude,
    required bool isMocked,
  }) async {
    try {
      final result = await _remoteDataSource.checkOut(
        latitude: latitude,
        longitude: longitude,
        isMocked: isMocked,
      );
      return Right(result);
    } on ApiException catch (e) {
      return Left(e.toFailure());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<AttendanceEntity>>> getMonthlyHistory({
    required int year,
    required int month,
  }) async {
    try {
      final result = await _remoteDataSource.getMonthlyHistory(
        year: year,
        month: month,
      );
      return Right(result);
    } on ApiException catch (e) {
      return Left(e.toFailure());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
