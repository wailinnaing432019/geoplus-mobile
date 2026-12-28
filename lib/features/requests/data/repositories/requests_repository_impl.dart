import '../../../../core/error/either.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/api_exception.dart';
import '../../domain/entities/request_entities.dart';
import '../../domain/repositories/requests_repository.dart';
import '../datasources/requests_remote_datasource.dart';

class RequestsRepositoryImpl implements RequestsRepository {
  RequestsRepositoryImpl(this._remoteDataSource);

  final RequestsRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, List<OvertimeRequestEntity>>> getOvertimeRequests() async {
    try {
      return Right(await _remoteDataSource.getOvertimeRequests());
    } on ApiException catch (e) {
      return Left(e.toFailure());
    } catch (_) {
      return const Left(ServerFailure('Unable to load overtime requests. Please try again.'));
    }
  }

  @override
  Future<Either<Failure, OvertimeRequestEntity>> submitOvertime({
    required String date,
    required String startTime,
    required String endTime,
    required String reason,
  }) async {
    try {
      return Right(
        await _remoteDataSource.submitOvertime(
          date: date,
          startTime: startTime,
          endTime: endTime,
          reason: reason,
        ),
      );
    } on ApiException catch (e) {
      return Left(e.toFailure());
    } catch (_) {
      return const Left(ServerFailure('Unable to submit overtime request. Please try again.'));
    }
  }

  @override
  Future<Either<Failure, List<AttendanceAdjustmentEntity>>> getAdjustments() async {
    try {
      return Right(await _remoteDataSource.getAdjustments());
    } on ApiException catch (e) {
      return Left(e.toFailure());
    } catch (_) {
      return const Left(ServerFailure('Unable to load adjustment requests. Please try again.'));
    }
  }

  @override
  Future<Either<Failure, AttendanceAdjustmentEntity>> submitAdjustment({
    required String date,
    String? requestedCheckIn,
    String? requestedCheckOut,
    required String reason,
  }) async {
    try {
      return Right(
        await _remoteDataSource.submitAdjustment(
          date: date,
          requestedCheckIn: requestedCheckIn,
          requestedCheckOut: requestedCheckOut,
          reason: reason,
        ),
      );
    } on ApiException catch (e) {
      return Left(e.toFailure());
    } catch (_) {
      return const Left(ServerFailure('Unable to submit adjustment request. Please try again.'));
    }
  }
}
