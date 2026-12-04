import '../../../../core/error/either.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/api_exception.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/entities/leave_request_entity.dart';
import '../../domain/repositories/leave_repository.dart';
import '../datasources/leave_remote_datasource.dart';

class LeaveRepositoryImpl implements LeaveRepository {
  LeaveRepositoryImpl(this._remoteDataSource);

  final LeaveRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, List<LeaveRequestEntity>>> getMyLeaves() async {
    try {
      final result = await _remoteDataSource.getMyLeaves();
      return Right(result);
    } on ApiException catch (e) {
      return Left(e.toFailure());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, LeaveRequestEntity>> submitLeave({
    required String leaveType,
    required String startDate,
    required String endDate,
    required String reason,
  }) async {
    try {
      final result = await _remoteDataSource.submitLeave(
        leaveType: leaveType,
        startDate: startDate,
        endDate: endDate,
        reason: reason,
      );
      return Right(result);
    } on ApiException catch (e) {
      return Left(e.toFailure());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, LeaveBalanceEntity>> getLeaveBalances() async {
    try {
      final result = await _remoteDataSource.getLeaveBalances();
      return Right(result);
    } on ApiException catch (e) {
      return Left(e.toFailure());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
