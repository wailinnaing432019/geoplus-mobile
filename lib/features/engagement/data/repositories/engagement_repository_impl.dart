import '../../../../core/error/either.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/api_exception.dart';
import '../../domain/entities/engagement_entities.dart';
import '../../domain/repositories/engagement_repository.dart';
import '../datasources/engagement_remote_datasource.dart';

class EngagementRepositoryImpl implements EngagementRepository {
  EngagementRepositoryImpl(this._remoteDataSource);

  final EngagementRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, List<HolidayEntity>>> getHolidays({int? year}) async {
    try {
      return Right(await _remoteDataSource.getHolidays(year: year));
    } on ApiException catch (e) {
      return Left(e.toFailure());
    } catch (_) {
      return const Left(ServerFailure('Unable to load holidays. Please try again.'));
    }
  }

  @override
  Future<Either<Failure, List<AnnouncementEntity>>> getAnnouncements() async {
    try {
      return Right(await _remoteDataSource.getAnnouncements());
    } on ApiException catch (e) {
      return Left(e.toFailure());
    } catch (_) {
      return const Left(ServerFailure('Unable to load announcements. Please try again.'));
    }
  }

  @override
  Future<Either<Failure, List<CompanyRuleEntity>>> getRules({String? category}) async {
    try {
      return Right(await _remoteDataSource.getRules(category: category));
    } on ApiException catch (e) {
      return Left(e.toFailure());
    } catch (_) {
      return const Left(ServerFailure('Unable to load company rules. Please try again.'));
    }
  }

  @override
  Future<Either<Failure, List<DirectoryCoworkerEntity>>> getDirectory({
    String? search,
  }) async {
    try {
      return Right(await _remoteDataSource.getDirectory(search: search));
    } on ApiException catch (e) {
      return Left(e.toFailure());
    } catch (_) {
      return const Left(ServerFailure('Unable to load employee directory. Please try again.'));
    }
  }
}
