import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/engagement_remote_datasource.dart';
import '../../data/repositories/engagement_repository_impl.dart';
import '../../domain/entities/engagement_entities.dart';
import '../../domain/repositories/engagement_repository.dart';

final engagementRemoteDataSourceProvider = Provider<EngagementRemoteDataSource>((ref) {
  return EngagementRemoteDataSource(ref.watch(dioClientProvider));
});

final engagementRepositoryProvider = Provider<EngagementRepository>((ref) {
  return EngagementRepositoryImpl(ref.watch(engagementRemoteDataSourceProvider));
});

final announcementsProvider = FutureProvider<List<AnnouncementEntity>>((ref) async {
  final res = await ref.read(engagementRepositoryProvider).getAnnouncements();
  return res.fold((f) => throw Exception(f.message), (list) => list);
});

final holidaysProvider = FutureProvider<List<HolidayEntity>>((ref) async {
  final res = await ref.read(engagementRepositoryProvider).getHolidays();
  return res.fold((f) => throw Exception(f.message), (list) => list);
});

final rulesProvider = FutureProvider.family<List<CompanyRuleEntity>, String?>((
  ref,
  category,
) async {
  final res = await ref.read(engagementRepositoryProvider).getRules(category: category);
  return res.fold((f) => throw Exception(f.message), (list) => list);
});

final directoryProvider = FutureProvider.family<List<DirectoryCoworkerEntity>, String?>((
  ref,
  search,
) async {
  final res = await ref.read(engagementRepositoryProvider).getDirectory(search: search);
  return res.fold((f) => throw Exception(f.message), (list) => list);
});
