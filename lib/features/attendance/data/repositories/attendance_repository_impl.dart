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
    } catch (_) {
      return const Left(ServerFailure('Unable to load attendance status. Please try again.'));
    }
  }

  @override
  Future<Either<Failure, AttendanceEntity>> checkIn({
    required double latitude,
    required double longitude,
    required bool isMocked,
    required bool isFieldWork,
    String? fieldWorkRemark,
    String? wifiBssid,
    String? photoPath,
  }) async {
    try {
      final result = await _remoteDataSource.checkIn(
        latitude: latitude,
        longitude: longitude,
        isMocked: isMocked,
        isFieldWork: isFieldWork,
        fieldWorkRemark: fieldWorkRemark,
        wifiBssid: wifiBssid,
        photoPath: photoPath,
      );
      return Right(result);
    } on ApiException catch (e) {
      return Left(e.toFailure());
    } catch (_) {
      return const Left(ServerFailure('Check-in could not be completed. Please try again.'));
    }
  }

  @override
  Future<Either<Failure, AttendanceEntity>> qrCheckIn({
    required String qrToken,
    double? latitude,
    double? longitude,
    String? photoPath,
  }) async {
    try {
      final result = await _remoteDataSource.qrCheckIn(
        qrToken: qrToken,
        latitude: latitude,
        longitude: longitude,
        photoPath: photoPath,
      );
      return Right(result);
    } on ApiException catch (e) {
      return Left(e.toFailure());
    } catch (_) {
      return const Left(ServerFailure('QR check-in could not be completed. Please try again.'));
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
    } catch (_) {
      return const Left(ServerFailure('Check-out could not be completed. Please try again.'));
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
    } catch (_) {
      return const Left(ServerFailure('Unable to load attendance history. Please try again.'));
    }
  }

  @override
  Future<Either<Failure, AttendanceCalendarPayload>> getMonthlyCalendar({
    required int year,
    required int month,
  }) async {
    try {
      final result = await _remoteDataSource.getMonthlyCalendar(
        year: year,
        month: month,
      );
      return Right(result);
    } on ApiException catch (e) {
      return Left(e.toFailure());
    } catch (_) {
      return const Left(ServerFailure('Unable to load monthly calendar. Please try again.'));
    }
  }
}
