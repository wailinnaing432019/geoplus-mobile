import '../../domain/entities/app_notification_entity.dart';

class AppNotificationModel extends AppNotificationEntity {
  const AppNotificationModel({
    required super.id,
    required super.type,
    required super.title,
    required super.message,
    super.link,
    super.readAt,
    super.createdAt,
  });

  factory AppNotificationModel.fromJson(Map<String, dynamic> json) {
    return AppNotificationModel(
      id: (json['id'] as String?) ?? '',
      type: (json['type'] as String?) ?? 'info',
      title: (json['title'] as String?) ?? '',
      message: (json['message'] as String?) ?? '',
      link: json['link'] as String?,
      readAt: json['read_at'] is String
          ? DateTime.tryParse(json['read_at'] as String)
          : null,
      createdAt: json['created_at'] is String
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }
}
