import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'dart:io' show Platform;

import 'package:movie_app/modules/noti/providers/notification_provider.dart';

class FirebaseMessagingService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  Future<void> initialize(NotificationProvider notificationProvider) async {
    await _firebaseMessaging.requestPermission();

    if (!kIsWeb &&
        (!Platform.isIOS ||
            !Platform.environment.containsKey('SIMULATOR_DEVICE_NAME'))) {
      try {
        final fcmToken = await _firebaseMessaging.getToken();
        debugPrint("FCM Token: $fcmToken");
      } catch (e) {
        debugPrint("FCM token error: $e");
      }
    }

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Got a message whilst in the foreground!');
      notificationProvider.addNotification(message);
    });
  }
}
