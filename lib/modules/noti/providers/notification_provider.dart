import 'package:flutter/material.dart';
import 'package:movie_app/modules/noti/models/notification_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class NotificationProvider extends ChangeNotifier {
  final SharedPreferences _prefs;
  List<NotificationModel> _notifications = [];
  int _unreadCount = 0;

  List<NotificationModel> get notifications => _notifications;
  int get unreadCount => _unreadCount;

  NotificationProvider(this._prefs) {
    _loadNotifications();
  }

  void _loadNotifications() {
    final notificationsJson = _prefs.getStringList('notifications') ?? [];
    _notifications =
        notificationsJson
            .map((json) => NotificationModel.fromJson(json))
            .toList();
    _unreadCount = _prefs.getInt('unreadCount') ?? 0;
    notifyListeners();
  }

  Future<void> addNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification != null) {
      final newNotification = NotificationModel(
        title: notification.title ?? 'No Title',
        body: notification.body ?? 'No Body',
        receivedAt: DateTime.now(),
      );
      _notifications.insert(0, newNotification);
      _unreadCount++;
      await _saveNotifications();
      notifyListeners();
    }
  }

  Future<void> markAllAsRead() async {
    _unreadCount = 0;
    await _prefs.setInt('unreadCount', 0);
    notifyListeners();
  }

  Future<void> _saveNotifications() async {
    final notificationsJson = _notifications.map((n) => n.toJson()).toList();
    await _prefs.setStringList('notifications', notificationsJson);
    await _prefs.setInt('unreadCount', _unreadCount);
  }
}
