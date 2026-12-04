import '../../../../core/error/either.dart';
import '../../../../core/error/failures.dart';
import '../entities/request_entities.dart';

abstract interface class RequestsRepository {
  Future<Either<Failure, List<OvertimeRequestEntity>>> getOvertimeRequests();

  Future<Either<Failure, OvertimeRequestEntity>> submitOvertime({
    required String date,
    required String startTime,
    required String endTime,
    required String reason,
  });

  Future<Either<Failure, List<AttendanceAdjustmentEntity>>> getAdjustments();

  Future<Either<Failure, AttendanceAdjustmentEntity>> submitAdjustment({
    required String date,
    String? requestedCheckIn,
    String? requestedCheckOut,
    required String reason,
  });
}
