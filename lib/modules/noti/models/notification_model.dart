import 'dart:convert';

class NotificationModel {
  final String title;
  final String body;
  final DateTime receivedAt;

  NotificationModel({
    required this.title,
    required this.body,
    required this.receivedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'body': body,
      'receivedAt': receivedAt.toIso8601String(),
    };
  }

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      title: map['title'] ?? '',
      body: map['body'] ?? '',
      receivedAt: DateTime.parse(map['receivedAt']),
    );
  }

  String toJson() => json.encode(toMap());

  factory NotificationModel.fromJson(String source) =>
      NotificationModel.fromMap(json.decode(source));
}
