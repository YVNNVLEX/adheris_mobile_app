import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../routes/routes_config.dart';
import '../network/device_token_repository.dart';

// ------------------------------------------------------------------ //
// Background handler — must be a top-level function (not a method).   //
// ------------------------------------------------------------------ //

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Firebase is already initialized by main() before this fires.
  // No UI work here — just data processing if needed.
}

// ------------------------------------------------------------------ //
// Service                                                              //
// ------------------------------------------------------------------ //

class PushNotificationService {
  PushNotificationService({DeviceTokenRepository? repository})
      : _repository = repository ?? DeviceTokenRepositoryImpl();

  final DeviceTokenRepository _repository;
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  // Android notification channel used for foreground messages.
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'adheris_default',
    'Notifications Adheris',
    description: 'Notifications de l\'application Adheris.',
    importance: Importance.high,
  );

  /// Call once at app startup (after Firebase.initializeApp).
  Future<void> initialize() async {
    await _setupLocalNotifications();
    await _requestPermissions();
    _registerBackgroundHandler();
    await _registerToken();
    _listenForeground();
    _listenTap();
  }

  // ---------------------------------------------------------------- //

  Future<void> _setupLocalNotifications() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/launcher_icon');

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _localNotifications.initialize(
      const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Tap on a foreground local notification — navigate via payload (action_url).
        final String? payload = response.payload;
        if (payload != null && payload.isNotEmpty) {
          router.go(payload);
        } else {
          router.go('/dashboard/notifications');
        }
      },
    );

    // Create the Android high-importance channel.
    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);
  }

  Future<void> _requestPermissions() async {
    final NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional) {
      // Foreground presentation on iOS.
      await _messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    }
  }

  void _registerBackgroundHandler() {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  }

  /// Get the FCM token and register it with the backend.
  Future<void> _registerToken() async {
    final String? token = await _messaging.getToken();
    if (token != null) {
      await _sendTokenToApi(token);
    }

    // Keep token fresh (rotated by FCM).
    _messaging.onTokenRefresh.listen(_sendTokenToApi);
  }

  Future<void> _sendTokenToApi(String token) async {
    final String platform = Platform.isIOS ? 'ios' : 'android';
    await _repository.register(token: token, platform: platform);
  }

  /// Show a local notification when a message arrives while app is in foreground.
  void _listenForeground() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final RemoteNotification? notification = message.notification;
      if (notification == null) return;

      _localNotifications.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            channelDescription: _channel.description,
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/launcher_icon',
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: message.data['action_url'],
      );
    });
  }

  /// Navigate when a notification is tapped (foreground or background).
  void _listenTap() {
    // App opened from terminated state via notification.
    _messaging.getInitialMessage().then((RemoteMessage? message) {
      if (message != null) {
        _handleNotificationTap(message.data);
      }
    });

    // App brought to foreground from background via notification tap.
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleNotificationTap(message.data);
    });
  }

  void _handleNotificationTap(Map<String, dynamic> data) {
    final String? route = _resolveRoute(data);
    if (route != null) {
      router.go(route);
    }
  }

  /// Map FCM metadata to an in-app route.
  String? _resolveRoute(Map<String, dynamic> data) {
    final String event = (data['event'] ?? '').toString().toUpperCase();
    final String? meetingId = data['meeting_id']?.toString();

    if (event.startsWith('MEETING_') && meetingId != null) {
      return '/dashboard/reunion/$meetingId';
    }
    if (event.startsWith('COTIS') || event == 'CERTIFICATE') {
      return '/dashboard/cotisation';
    }
    if (event.startsWith('GROUP_ORDER')) {
      return '/dashboard/boutique';
    }
    if (event.startsWith('DON')) {
      return '/dashboard/don';
    }

    return '/dashboard/notifications';
  }

  // ---------------------------------------------------------------- //
  // Called on logout — remove token from backend.                     //
  // ---------------------------------------------------------------- //

  Future<void> unregisterCurrentToken() async {
    final String? token = await _messaging.getToken();
    if (token != null) {
      await _repository.unregister(token: token);
    }
  }
}
