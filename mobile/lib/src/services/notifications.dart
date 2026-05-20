import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../config.dart';
import '../router.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {}
}

class NotificationsService {
  NotificationsService._();

  static final NotificationsService instance = NotificationsService._();

  final _local = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    try {
      await Firebase.initializeApp();
    } catch (e) {
      if (kDebugMode) {
        // ignore: avoid_print
        print('Firebase init skipped/failed: $e');
      }
      return;
    }

    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    await _initLocalNotifications();
    await _initFcm();
  }

  Future<void> _initLocalNotifications() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    const init = InitializationSettings(android: android, iOS: ios);

    await _local.initialize(
      init,
      onDidReceiveNotificationResponse: (resp) {
        final payload = resp.payload;
        if (payload == null || payload.isEmpty) return;
        final data = jsonDecode(payload) as Map<String, dynamic>;
        final date = data['date'] as String?;
        if (date != null) {
          AppRouter.openBriefDate(date);
        }
      },
    );

    const channel = AndroidNotificationChannel(
      'morning_briefs',
      'Morning Briefs',
      description: 'Daily morning market brief notifications',
      importance: Importance.high,
    );

    await _local
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  Future<void> _initFcm() async {
    final messaging = FirebaseMessaging.instance;

    await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    await messaging.subscribeToTopic(AppConfig.fcmTopic);

    FirebaseMessaging.onMessage.listen((message) async {
      await _showLocalForRemote(message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      final date = message.data['date'];
      if (date is String && date.isNotEmpty) {
        AppRouter.openBriefDate(date);
      }
    });

    final initial = await messaging.getInitialMessage();
    if (initial != null) {
      final date = initial.data['date'];
      if (date is String && date.isNotEmpty) {
        AppRouter.openBriefDate(date);
      }
    }
  }

  Future<void> _showLocalForRemote(RemoteMessage message) async {
    final notification = message.notification;
    final title = notification?.title ?? 'Morning Market Brief';
    final body = notification?.body ?? '';
    final date = message.data['date'];
    final payload = jsonEncode({
      if (date is String && date.isNotEmpty) 'date': date,
    });

    const androidDetails = AndroidNotificationDetails(
      'morning_briefs',
      'Morning Briefs',
      channelDescription: 'Daily morning market brief notifications',
      importance: Importance.high,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails(presentAlert: true, presentSound: true);

    await _local.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      const NotificationDetails(android: androidDetails, iOS: iosDetails),
      payload: payload,
    );
  }
}

