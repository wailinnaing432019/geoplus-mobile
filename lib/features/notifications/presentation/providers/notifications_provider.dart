import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/datasources/notifications_remote_datasource.dart';
import '../../domain/entities/app_notification_entity.dart';

final notificationsDataSourceProvider = Provider<NotificationsRemoteDataSource>((ref) {
  return NotificationsRemoteDataSource(ref.watch(dioClientProvider));
});

class NotificationsState {
  const NotificationsState({
    this.items = const [],
    this.unreadCount = 0,
  });

  final List<AppNotificationEntity> items;
  final int unreadCount;
}

class NotificationsNotifier extends AsyncNotifier<NotificationsState> {
  @override
  Future<NotificationsState> build() async {
    final userUuid = ref.watch(
      authProvider.select((asyncAuth) => asyncAuth.asData?.value.user?.uuid),
    );
    if (userUuid == null) {
      return const NotificationsState();
    }

    final ds = ref.read(notificationsDataSourceProvider);
    try {
      final res = await ds.fetchNotifications();
      return NotificationsState(items: res.items, unreadCount: res.unreadCount);
    } catch (_) {
      return const NotificationsState();
    }
  }

  Future<void> refresh() async {
    if (ref.read(authProvider).asData?.value.isAuthenticated != true) return;
    final ds = ref.read(notificationsDataSourceProvider);
    try {
      final res = await ds.fetchNotifications();
      state = AsyncData(
        NotificationsState(items: res.items, unreadCount: res.unreadCount),
      );
    } catch (_) {}
  }

  Future<void> markAsRead(String id) async {
    final ds = ref.read(notificationsDataSourceProvider);
    final current = state.asData?.value ?? const NotificationsState();
    try {
      await ds.markAsRead(id);
      final updated = current.items.map((n) {
        if (n.id == id && n.readAt == null) {
          return AppNotificationEntity(
            id: n.id,
            type: n.type,
            title: n.title,
            message: n.message,
            link: n.link,
            readAt: DateTime.now(),
            createdAt: n.createdAt,
          );
        }
        return n;
      }).toList();
      final unread = updated.where((n) => n.isUnread).length;
      state = AsyncData(NotificationsState(items: updated, unreadCount: unread));
    } catch (_) {}
  }

  Future<void> markAllAsRead() async {
    final ds = ref.read(notificationsDataSourceProvider);
    final current = state.asData?.value ?? const NotificationsState();
    try {
      await ds.markAllAsRead();
      final now = DateTime.now();
      final updated = current.items
          .map(
            (n) => AppNotificationEntity(
              id: n.id,
              type: n.type,
              title: n.title,
              message: n.message,
              link: n.link,
              readAt: n.readAt ?? now,
              createdAt: n.createdAt,
            ),
          )
          .toList();
      state = AsyncData(NotificationsState(items: updated, unreadCount: 0));
    } catch (_) {}
  }
}

final notificationsProvider =
    AsyncNotifierProvider<NotificationsNotifier, NotificationsState>(
  NotificationsNotifier.new,
);
