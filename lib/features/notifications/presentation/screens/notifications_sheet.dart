import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../../core/services/push_notification_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/notifications_provider.dart';

class NotificationsSheet extends ConsumerWidget {
  const NotificationsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifAsync = ref.watch(notificationsProvider);
    final lang = ref.watch(localeProvider);
    final s = AppStrings.of(lang);

    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      expand: false,
      builder: (ctx, scrollController) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
              child: Row(
                children: [
                  const Icon(
                    Icons.notifications_outlined,
                    color: Color(0xFF059669),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      s.notificationsTitle,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Test Push Notification',
                    onPressed: () async {
                      String title = 'Test Push';
                      String body = '';
                      bool isSuccess = false;
                      try {
                        final syncErr = await ref
                            .read(pushNotificationServiceProvider)
                            .syncTokenWithBackend();
                        if (syncErr != null) {
                          title = 'Device Token Error';
                          body = syncErr;
                        } else {
                          final res = await ref
                              .read(dioClientProvider)
                              .post('/notifications/test-push');
                          isSuccess = true;
                          title = 'Push Sent';
                          body = res.data?['message']?.toString() ??
                              'Test push dispatched!';
                        }
                      } on DioException catch (e) {
                        final data = e.response?.data;
                        title = 'Push Failed (${e.response?.statusCode ?? 'Error'})';
                        if (data is Map) {
                          final msg = data['message']?.toString() ?? 'Request failed';
                          final errors = data['errors'];
                          body = errors is Map
                              ? '$msg\n\nhas_fcm_token: ${errors['has_fcm_token']}\npush_alerts_enabled: ${errors['push_alerts_enabled']}\nproject_id_configured: ${errors['project_id_configured']}\ncredentials_configured: ${errors['credentials_configured']}'
                              : msg;
                        } else {
                          body = e.message ?? 'Test push failed';
                        }
                      } catch (e) {
                        title = 'Push Error';
                        body = e.toString();
                      }

                      if (!context.mounted) return;
                      await showDialog<void>(
                        context: context,
                        builder: (dCtx) => AlertDialog(
                          title: Row(
                            children: [
                              Icon(
                                isSuccess
                                    ? Icons.check_circle_rounded
                                    : Icons.error_outline_rounded,
                                color: isSuccess
                                    ? const Color(0xFF059669)
                                    : const Color(0xFFDC2626),
                              ),
                              const SizedBox(width: 8),
                              Expanded(child: Text(title)),
                            ],
                          ),
                          content: Text(body),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(dCtx).pop(),
                              child: const Text('OK'),
                            ),
                          ],
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.send_to_mobile_rounded,
                      color: Color(0xFF059669),
                      size: 20,
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        ref.read(notificationsProvider.notifier).markAllAsRead(),
                    child: Text(
                      s.markAllRead,
                      style: const TextStyle(
                        color: Color(0xFF059669),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: notifAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          s.unexpectedErrorMsg,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.textMuted),
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.emerald,
                          ),
                          onPressed: () => ref.invalidate(notificationsProvider),
                          child: Text(s.retryBtn),
                        ),
                      ],
                    ),
                  ),
                ),
                data: (state) {
                  if (state.items.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: () =>
                          ref.read(notificationsProvider.notifier).refresh(),
                      child: ListView(
                        controller: scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          const SizedBox(height: 60),
                          Center(
                            child: Text(
                              s.noNotifications,
                              style: const TextStyle(color: AppColors.textMuted),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () =>
                        ref.read(notificationsProvider.notifier).refresh(),
                    child: ListView.separated(
                      controller: scrollController,
                      padding: const EdgeInsets.all(14),
                      itemCount: state.items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (_, index) {
                        final item = state.items[index];
                        final timestamp = item.createdAt != null
                            ? DateFormat('MMM d, HH:mm')
                                .format(item.createdAt!.toLocal())
                            : '';

                        return InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            if (item.isUnread) {
                              ref
                                  .read(notificationsProvider.notifier)
                                  .markAsRead(item.id);
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: item.isUnread
                                  ? const Color(0xFFECFDF5)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: item.isUnread
                                    ? const Color(0xFFA7F3D0)
                                    : const Color(0xFFE2E8F0),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  margin: const EdgeInsets.only(top: 4),
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: item.isUnread
                                        ? const Color(0xFF059669)
                                        : const Color(0xFFCBD5E1),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              item.title,
                                              style: const TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w600,
                                                color: Color(0xFF0F172A),
                                              ),
                                            ),
                                          ),
                                          if (timestamp.isNotEmpty)
                                            Text(
                                              timestamp,
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: Color(0xFF64748B),
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        item.message,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: Color(0xFF475569),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
