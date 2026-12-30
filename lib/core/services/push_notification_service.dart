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
  final service = PushNotificationService(
    ref,
    ref.watch(dioClientProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});

class PushNotificationService {
  PushNotificationService(this._ref, this._dioClient);

  final Ref _ref;
  final DioClient _dioClient;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  Future<void>? _initFuture;
  bool _firebaseReady = false;
  String? _lastToken;
  Completer<String?>? _tokenCompleter;
  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onOpenedSub;
  StreamSubscription<String>? _onTokenRefreshSub;

  Future<void> initialize() {
    return _initFuture ??= _performInitialize();
  }

  Future<void> _performInitialize() async {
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

    await _onMessageSub?.cancel();
    _onMessageSub = FirebaseMessaging.onMessage.listen((message) {
      _showForegroundNotification(message);
      _ref.invalidate(notificationsProvider);
    });

    await _onOpenedSub?.cancel();
    _onOpenedSub = FirebaseMessaging.onMessageOpenedApp.listen((_) {
      _ref.invalidate(notificationsProvider);
    });

    final initialMsg = await messaging.getInitialMessage();
    if (initialMsg != null) {
      _ref.invalidate(notificationsProvider);
    }

    await _onTokenRefreshSub?.cancel();
    _onTokenRefreshSub = messaging.onRegistered.listen((token) {
      _lastToken = token;
      if (_tokenCompleter != null && !_tokenCompleter!.isCompleted) {
        _tokenCompleter!.complete(token);
      }
      _sendTokenToBackend(token);
    });
  }

  Future<String?> syncTokenWithBackend() async {
    if (!_firebaseReady) {
      await initialize();
    }
    if (!_firebaseReady) {
      return 'Firebase is not initialized (check google-services.json & Play Services).';
    }

    try {
      // ignore: deprecated_member_use
      String? token = await FirebaseMessaging.instance.getToken();

      if (token == null || token.isEmpty) {
        _tokenCompleter = Completer<String?>();
        await FirebaseMessaging.instance.register();
        token = await _tokenCompleter!.future.timeout(
          const Duration(seconds: 4),
          onTimeout: () => _lastToken,
        );
      }

      if (token != null && token.isNotEmpty) {
        _lastToken = token;
        await _sendTokenToBackend(token);
        return null;
      }
      return 'Device did not return an FCM token (check Google Play Services & internet).';
    } catch (e) {
      debugPrint('Failed to register FCM token: $e');
      return 'FCM token error: $e';
    }
  }

  Future<void> clearSession() async {
    _lastToken = null;
    if (_tokenCompleter != null && !_tokenCompleter!.isCompleted) {
      _tokenCompleter!.complete(null);
    }
    _tokenCompleter = null;
    try {
      await _localNotifications.cancelAll();
    } catch (_) {}
    if (_firebaseReady) {
      try {
        await FirebaseMessaging.instance.unregister();
      } catch (_) {}
    }
  }

  Future<void> _sendTokenToBackend(String token) async {
    try {
      final authToken = await _ref.read(secureStorageServiceProvider).getToken();
      if (authToken == null || authToken.isEmpty) return;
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
      const InitializationSettings(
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
      message.hashCode,
      title ?? 'GeoPlus',
      body ?? '',
      NotificationDetails(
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
