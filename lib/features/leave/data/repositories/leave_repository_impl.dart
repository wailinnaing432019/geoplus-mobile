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
    } catch (_) {
      return const Left(ServerFailure('Unable to load leaves. Please try again.'));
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
    } catch (_) {
      return const Left(ServerFailure('Unable to submit leave request. Please try again.'));
    }
  }

  @override
  Future<Either<Failure, LeaveRequestEntity>> updateLeave({
    required String uuid,
    required String leaveType,
    required String startDate,
    required String endDate,
    required String reason,
  }) async {
    try {
      final result = await _remoteDataSource.updateLeave(
        uuid: uuid,
        leaveType: leaveType,
        startDate: startDate,
        endDate: endDate,
        reason: reason,
      );
      return Right(result);
    } on ApiException catch (e) {
      return Left(e.toFailure());
    } catch (_) {
      return const Left(ServerFailure('Unable to update leave request. Please try again.'));
    }
  }

  @override
  Future<Either<Failure, void>> cancelLeave({required String uuid}) async {
    try {
      await _remoteDataSource.cancelLeave(uuid: uuid);
      return const Right(null);
    } on ApiException catch (e) {
      return Left(e.toFailure());
    } catch (_) {
      return const Left(ServerFailure('Unable to cancel leave request. Please try again.'));
    }
  }

  @override
  Future<Either<Failure, LeaveBalanceEntity>> getLeaveBalances() async {
    try {
      final result = await _remoteDataSource.getLeaveBalances();
      return Right(result);
    } on ApiException catch (e) {
      return Left(e.toFailure());
    } catch (_) {
      return const Left(ServerFailure('Unable to load leave balances. Please try again.'));
    }
  }

  @override
  Future<Either<Failure, List<LeaveTypeEntity>>> getLeaveTypes() async {
    try {
      final result = await _remoteDataSource.getLeaveTypes();
      return Right(result);
    } on ApiException catch (e) {
      return Left(e.toFailure());
    } catch (_) {
      return const Left(ServerFailure('Unable to load leave types. Please try again.'));
    }
  }
}
