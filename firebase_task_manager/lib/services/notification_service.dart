import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  // FCM notification payloads are displayed by Android automatically while
  // the app is backgrounded. Keep this handler for background data work.
  // Firebase is initialized in main() before this handler is registered.
}

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _local = FlutterLocalNotificationsPlugin();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  GlobalKey<NavigatorState>? _navigatorKey;
  bool _initialized = false;

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'task_updates',
    'Task updates',
    description: 'Task manager push notifications',
    importance: Importance.high,
  );

  Future<void> initialize(GlobalKey<NavigatorState> navigatorKey) async {
    if (_initialized) return;
    _initialized = true;
    _navigatorKey = navigatorKey;

    await _messaging.requestPermission(alert: true, badge: true, sound: true);

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _local.initialize(
      settings,
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null && payload.isNotEmpty) {
          _openFromData(Map<String, dynamic>.from(jsonDecode(payload) as Map));
        }
      },
    );
    await _local
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    // Save the current device token and keep it updated after token rotation.
    await _saveCurrentToken();
    _messaging.onTokenRefresh.listen((token) => _saveToken(token));
    _auth.authStateChanges().listen((user) {
      if (user != null) _saveCurrentToken();
    });

    FirebaseMessaging.onMessage.listen(_showForegroundNotification);
    FirebaseMessaging.onMessageOpenedApp.listen((message) => _openFromData(message.data));

    // Handles a notification tap that launched a terminated app.
    final initial = await _messaging.getInitialMessage();
    if (initial != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openFromData(initial.data));
    }
  }

  Future<void> _saveCurrentToken() async {
    final token = await _messaging.getToken();
    if (token != null) await _saveToken(token);
  }

  Future<void> _saveToken(String token) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('fcmTokens')
        .doc(token)
        .set({'token': token, 'updatedAt': FieldValue.serverTimestamp(), 'platform': 'android'});
  }

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    final title = message.notification?.title ?? message.data['title']?.toString() ?? 'Task update';
    final body = message.notification?.body ?? message.data['body']?.toString() ?? 'You have a task notification.';
    await _local.show(
      message.hashCode,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'task_updates',
          'Task updates',
          channelDescription: 'Task manager push notifications',
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
      payload: jsonEncode(message.data),
    );
  }

  void _openFromData(Map<String, dynamic> data) {
    final taskId = data['taskId']?.toString();
    final nav = _navigatorKey?.currentState;
    if (nav == null) return;
    if (taskId != null && taskId.isNotEmpty) {
      nav.pushNamed('/task-details', arguments: taskId);
    } else {
      nav.pushNamed('/tasks');
    }
  }
}
