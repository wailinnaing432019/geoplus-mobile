import '../../../../core/error/either.dart';
import '../../../../core/error/failures.dart';
import '../entities/attendance_entity.dart';

abstract interface class AttendanceRepository {
  Future<Either<Failure, AttendanceEntity?>> getTodayAttendance();

  Future<Either<Failure, AttendanceEntity>> checkIn({
    required double latitude,
    required double longitude,
    required bool isMocked,
    required bool isFieldWork,
    String? photoPath,
  });

  Future<Either<Failure, AttendanceEntity>> checkOut({
    required double latitude,
    required double longitude,
    required bool isMocked,
  });

  Future<Either<Failure, List<AttendanceEntity>>> getMonthlyHistory({
    required int year,
    required int month,
  });
}
