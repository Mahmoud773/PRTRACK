import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'firebase_options.dart';
import 'src/app_controller.dart';
import 'src/ui/shell.dart';
import 'src/web_foreground_notify.dart';

final notificationsPlugin = FlutterLocalNotificationsPlugin();
final appController = AppController();

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initializeDateFormatting('ar');
  await initializeDateFormatting('en');
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  runApp(PrApp(controller: appController));
  unawaited(_bindPush());
}

Future<void> _bindPush() async {
  if (!kIsWeb) {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    await notificationsPlugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload == null || payload.isEmpty) return;
        appController.openFromPush({'requestId': payload});
      },
    );
  }
  FirebaseMessaging.onMessage.listen((message) async {
    final data = message.data;
    final id = data['notificationId']?.toString() ?? '';
    if (id.isEmpty || await appController.pushSeen(id)) return;
    await appController.rememberPush(id);
    if (data['type'] == 'account_deleted') {
      appController.openFromPush(data);
      return;
    }
    final title = message.notification?.title ?? 'PR TRACK';
    final body = message.notification?.body ?? '';
    if (kIsWeb) {
      showWebNotification(title, body);
      return;
    }
    await notificationsPlugin.show(
      id.hashCode,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'pr_track',
          'PR TRACK',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      payload: data['requestId']?.toString(),
    );
  });
  FirebaseMessaging.onMessageOpenedApp.listen(appController.openFromMessage);
  RemoteMessage? initial;
  try {
    initial = await FirebaseMessaging.instance.getInitialMessage().timeout(const Duration(seconds: 4));
  } on TimeoutException {
    initial = null;
  }
  if (initial != null) appController.openFromMessage(initial);
}

extension on AppController {
  void openFromMessage(RemoteMessage message) => openFromPush(message.data);
}
