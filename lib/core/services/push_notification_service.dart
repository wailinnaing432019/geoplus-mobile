import 'dart:async';
import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/notifications/presentation/providers/notifications_provider.dart';
import '../network/dio_client.dart';
import '../providers/core_providers.dart';

const AndroidNotificationChannel _geoPlusChannel = AndroidNotificationChannel(
  'geoplus_high_importance',
  'GeoPlus Alerts',
  description: 'Notifications for leave, overtime, attendance, and announcements.',
  importance: Importance.max,
);

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
  } catch (e) {
    debugPrint('FCM background init skipped: $e');
  }
}

final pushNotificationServiceProvider = Provider<PushNotificationService>((ref) {
  return PushNotificationService(
    ref,
    ref.watch(dioClientProvider),
  );
});

class PushNotificationService {
  PushNotificationService(this._ref, this._dioClient);

  final Ref _ref;
  final DioClient _dioClient;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  bool _firebaseReady = false;
  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onOpenedSub;
  StreamSubscription<String>? _onTokenRefreshSub;

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    try {
      await _initLocalNotifications();
    } catch (e) {
      debugPrint('Local notifications init skipped: $e');
    }

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      _firebaseReady = true;
    } catch (e) {
      debugPrint('Firebase not configured yet (push disabled): $e');
      return;
    }

    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    await messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    _onMessageSub = FirebaseMessaging.onMessage.listen((message) {
      _showForegroundNotification(message);
      _ref.invalidate(notificationsProvider);
    });

    _onOpenedSub = FirebaseMessaging.onMessageOpenedApp.listen((_) {
      _ref.invalidate(notificationsProvider);
    });

    final initialMsg = await messaging.getInitialMessage();
    if (initialMsg != null) {
      _ref.invalidate(notificationsProvider);
    }

    _onTokenRefreshSub = messaging.onRegistered.listen((token) {
      _sendTokenToBackend(token);
    });
  }

  Future<void> syncTokenWithBackend() async {
    if (!_firebaseReady) {
      await initialize();
    }
    if (!_firebaseReady) return;

    try {
      await FirebaseMessaging.instance.register();
    } catch (e) {
      debugPrint('Failed to register FCM token: $e');
    }
  }

  Future<void> _sendTokenToBackend(String token) async {
    try {
      final platform = !kIsWeb && Platform.isIOS ? 'ios' : 'android';
      await _dioClient.put(
        '/me/push-token',
        data: {
          'fcm_token': token,
          'platform': platform,
          'push_alerts_enabled': true,
        },
      );
    } catch (e) {
      debugPrint('Failed to sync FCM token: $e');
    }
  }

  Future<void> _initLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _localNotifications.initialize(
      settings: const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
    );

    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      await androidPlugin.createNotificationChannel(_geoPlusChannel);
      await androidPlugin.requestNotificationsPermission();
    }
  }

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    final notification = message.notification;
    final title = notification?.title ?? message.data['title']?.toString();
    final body = notification?.body ?? message.data['body']?.toString();
    if (title == null && body == null) return;

    await _localNotifications.show(
      id: message.hashCode,
      title: title ?? 'GeoPlus',
      body: body ?? '',
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _geoPlusChannel.id,
          _geoPlusChannel.name,
          channelDescription: _geoPlusChannel.description,
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }

  void dispose() {
    _onMessageSub?.cancel();
    _onOpenedSub?.cancel();
    _onTokenRefreshSub?.cancel();
  }
}
