import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/engagement_entities.dart';

class EngagementRemoteDataSource {
  EngagementRemoteDataSource(this._dioClient);

  final DioClient _dioClient;

  Future<List<HolidayEntity>> getHolidays({int? year}) async {
    final response = await _dioClient.get(
      ApiEndpoints.holidays,
      queryParameters: year != null ? {'year': year} : null,
    );
    final list = (response.data as Map<String, dynamic>)['data'] as List<dynamic>? ?? const [];
    return list.whereType<Map<String, dynamic>>().map((j) {
      return HolidayEntity(
        uuid: (j['uuid'] as String?) ?? '',
        title: (j['title'] as String?) ?? '',
        date: (j['date'] as String?) ?? '',
        type: (j['type'] as String?) ?? 'public_holiday',
        description: j['description'] as String?,
      );
    }).toList();
  }

  Future<List<AnnouncementEntity>> getAnnouncements() async {
    final response = await _dioClient.get(ApiEndpoints.announcements);
    final list = (response.data as Map<String, dynamic>)['data'] as List<dynamic>? ?? const [];
    return list.whereType<Map<String, dynamic>>().map((j) {
      final author = j['author'] is Map<String, dynamic>
          ? (j['author'] as Map<String, dynamic>)['name'] as String?
          : null;
      return AnnouncementEntity(
        uuid: (j['uuid'] as String?) ?? '',
        title: (j['title'] as String?) ?? '',
        content: (j['content'] as String?) ?? '',
        isPinned: (j['is_pinned'] as bool?) ?? false,
        publishedAt: j['published_at'] as String?,
        authorName: author,
      );
    }).toList();
  }

  Future<List<CompanyRuleEntity>> getRules({String? category}) async {
    final response = await _dioClient.get(
      ApiEndpoints.rules,
      queryParameters: (category != null && category.isNotEmpty)
          ? {'category': category}
          : null,
    );
    final list = (response.data as Map<String, dynamic>)['data'] as List<dynamic>? ?? const [];
    return list.whereType<Map<String, dynamic>>().map((j) {
      return CompanyRuleEntity(
        uuid: (j['uuid'] as String?) ?? '',
        category: (j['category'] as String?) ?? 'General',
        title: (j['title'] as String?) ?? '',
        content: (j['content'] as String?) ?? '',
        sortOrder: (j['sort_order'] as num?)?.toInt() ?? 0,
      );
    }).toList();
  }

  Future<List<DirectoryCoworkerEntity>> getDirectory({String? search}) async {
    final response = await _dioClient.get(
      ApiEndpoints.employeeDirectory,
      queryParameters: (search != null && search.trim().isNotEmpty)
          ? {'search': search.trim()}
          : null,
    );
    final list = (response.data as Map<String, dynamic>)['data'] as List<dynamic>? ?? const [];
    return list.whereType<Map<String, dynamic>>().map((j) {
      final branchName = j['branch'] is Map<String, dynamic>
          ? (j['branch'] as Map<String, dynamic>)['name'] as String?
          : null;
      return DirectoryCoworkerEntity(
        uuid: (j['uuid'] as String?) ?? '',
        employeeCode: j['employee_code'] as String?,
        name: (j['name'] as String?) ?? '',
        role: (j['role'] as String?) ?? 'employee',
        department: j['department'] as String?,
        email: j['email'] as String?,
        phone: j['phone'] as String?,
        avatarUrl: j['avatar_url'] as String?,
        branchName: branchName,
      );
    }).toList();
  }
}
