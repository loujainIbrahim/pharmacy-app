import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:phar_app/core/network/cacheHelper.dart';

import '../core/network/shared.dart';

Future<void> handler(RemoteMessage message) async {
  print('🔔 Background Notification received');
  print('Title: ${message.notification?.title}');
  print('Body: ${message.notification?.body}');
  print('Data: ${message.data}');
}

class FirebaseApi {
  final _firebaseMessaging = FirebaseMessaging.instance;

  Future<void> initNotifications() async {
    // Request permissions (for iOS and Android 13+)
    await _firebaseMessaging.requestPermission();

    // Get and print token
    final fcmToken = await _firebaseMessaging.getToken();
    print('📱 FCM Token: $fcmToken');
    setFcmToken(fcmToken!);
    // Background handler
    FirebaseMessaging.onBackgroundMessage(handler);

    // Foreground message listener
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('🔥 Foreground message received');
      print('Title: ${message.notification?.title}');
      print('Body: ${message.notification?.body}');
      print('Data: ${message.data}');

      // You can also trigger a UI alert here (e.g., using a callback)
    });
  }
  void initForegroundListener(BuildContext context) {
    FirebaseMessaging.onMessage.listen((message) {
      final title = message.notification?.title ?? 'No title';
      final body = message.notification?.body ?? 'No body';

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            )
          ],
        ),
      );
    });
  }

}
