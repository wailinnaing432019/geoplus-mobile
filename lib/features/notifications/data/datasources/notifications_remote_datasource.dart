import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/app_notification_model.dart';

class NotificationsPayload {
  const NotificationsPayload({
    required this.items,
    required this.unreadCount,
  });

  final List<AppNotificationModel> items;
  final int unreadCount;
}

class NotificationsRemoteDataSource {
  NotificationsRemoteDataSource(this._dioClient);

  final DioClient _dioClient;

  Future<NotificationsPayload> fetchNotifications() async {
    final response = await _dioClient.get(
      ApiEndpoints.notifications,
      queryParameters: {'limit': 30},
    );
    final envelope = response.data as Map<String, dynamic>;
    final data = envelope['data'] as Map<String, dynamic>? ?? const {};
    final rawItems = data['items'] as List<dynamic>? ?? const [];
    final items = rawItems
        .whereType<Map<String, dynamic>>()
        .map(AppNotificationModel.fromJson)
        .toList();

    return NotificationsPayload(
      items: items,
      unreadCount: (data['unread_count'] as num?)?.toInt() ?? 0,
    );
  }

  Future<void> markAsRead(String id) async {
    await _dioClient.post('${ApiEndpoints.notifications}/$id/read');
  }

  Future<void> markAllAsRead() async {
    await _dioClient.post(ApiEndpoints.notificationsReadAll);
  }
}
