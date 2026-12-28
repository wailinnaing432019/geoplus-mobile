import '../../../../core/error/either.dart';
import '../../../../core/error/failures.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../entities/leave_request_entity.dart';

abstract interface class LeaveRepository {
  Future<Either<Failure, List<LeaveRequestEntity>>> getMyLeaves();

  Future<Either<Failure, LeaveBalanceEntity>> getLeaveBalances();

  Future<Either<Failure, List<LeaveTypeEntity>>> getLeaveTypes();

  Future<Either<Failure, LeaveRequestEntity>> submitLeave({
    required String leaveType,
    required String startDate,
    required String endDate,
    required String reason,
  });

  Future<Either<Failure, LeaveRequestEntity>> updateLeave({
    required String uuid,
    required String leaveType,
    required String startDate,
    required String endDate,
    required String reason,
  });

  Future<Either<Failure, void>> cancelLeave({required String uuid});
}
