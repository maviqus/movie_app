import 'package:cloud_firestore/cloud_firestore.dart';

/// Model cho suất chiếu
class Showtime {
  final String id;
  final String movieId;
  final String cinemaId;
  final String screenId;
  final DateTime startTime;
  final DateTime endTime;
  final String date; // Format: "2026-01-30"
  final String format; // "2D", "3D", "IMAX"
  final String language; // "Phụ đề", "Lồng tiếng"
  final Map<String, int> prices; // {regular: 45000, vip: 70000, couple: 150000}
  final int availableSeats;
  final String status; // "available", "almost_full", "full"

  Showtime({
    required this.id,
    required this.movieId,
    required this.cinemaId,
    required this.screenId,
    required this.startTime,
    required this.endTime,
    required this.date,
    required this.format,
    required this.language,
    required this.prices,
    required this.availableSeats,
    required this.status,
  });

  factory Showtime.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Showtime(
      id: doc.id,
      movieId: data['movieId'] ?? '',
      cinemaId: data['cinemaId'] ?? '',
      screenId: data['screenId'] ?? '',
      startTime: (data['startTime'] as Timestamp).toDate(),
      endTime: (data['endTime'] as Timestamp).toDate(),
      date: data['date'] ?? '',
      format: data['format'] ?? '2D',
      language: data['language'] ?? 'Phụ đề',
      prices: Map<String, int>.from(data['prices'] ?? {}),
      availableSeats: data['availableSeats'] ?? 0,
      status: data['status'] ?? 'available',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'movieId': movieId,
      'cinemaId': cinemaId,
      'screenId': screenId,
      'startTime': Timestamp.fromDate(startTime),
      'endTime': Timestamp.fromDate(endTime),
      'date': date,
      'format': format,
      'language': language,
      'prices': prices,
      'availableSeats': availableSeats,
      'status': status,
    };
  }
}
