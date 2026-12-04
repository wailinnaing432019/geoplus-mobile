import '../../../../core/error/either.dart';
import '../../../../core/error/failures.dart';
import '../entities/engagement_entities.dart';

abstract interface class EngagementRepository {
  Future<Either<Failure, List<HolidayEntity>>> getHolidays({int? year});

  Future<Either<Failure, List<AnnouncementEntity>>> getAnnouncements();

  Future<Either<Failure, List<CompanyRuleEntity>>> getRules({String? category});

  Future<Either<Failure, List<DirectoryCoworkerEntity>>> getDirectory({String? search});
}
