import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:movie_app/modules/booking/models/seat_model.dart';
import 'package:movie_app/modules/booking/models/concession_model.dart';

/// Enum cho trạng thái booking
enum BookingStatus {
  pending, // Đang chờ thanh toán
  confirmed, // Đã thanh toán
  cancelled, // Đã hủy
  expired; // Hết hạn

  String get displayName {
    switch (this) {
      case BookingStatus.pending:
        return 'Chờ thanh toán';
      case BookingStatus.confirmed:
        return 'Đã xác nhận';
      case BookingStatus.cancelled:
        return 'Đã hủy';
      case BookingStatus.expired:
        return 'Hết hạn';
    }
  }
}

/// Model cho đơn đặt vé
class Booking {
  final String id;
  final String userId;
  final String showtimeId;
  final String cinemaName;
  final String screenName;
  final String movieTitle;
  final String moviePoster;
  final DateTime startTime;
  final List<BookedSeat> seats;
  final List<BookedConcession> concessions;
  final int subtotal; // Tổng tiền vé
  final int concessionTotal; // Tổng tiền bắp nước
  final int totalAmount; // Tổng cộng
  final BookingStatus status;
  final String? paymentId;
  final String? qrCode;
  final DateTime createdAt;
  final DateTime expiresAt;
  final DateTime? confirmedAt;

  Booking({
    required this.id,
    required this.userId,
    required this.showtimeId,
    required this.cinemaName,
    required this.screenName,
    required this.movieTitle,
    required this.moviePoster,
    required this.startTime,
    required this.seats,
    required this.concessions,
    required this.subtotal,
    required this.concessionTotal,
    required this.totalAmount,
    required this.status,
    this.paymentId,
    this.qrCode,
    required this.createdAt,
    required this.expiresAt,
    this.confirmedAt,
  });

  factory Booking.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Booking(
      id: doc.id,
      userId: data['userId'] ?? '',
      showtimeId: data['showtimeId'] ?? '',
      cinemaName: data['cinemaName'] ?? '',
      screenName: data['screenName'] ?? '',
      movieTitle: data['movieTitle'] ?? '',
      moviePoster: data['moviePoster'] ?? '',
      startTime: (data['startTime'] as Timestamp).toDate(),
      seats:
          (data['seats'] as List<dynamic>)
              .map((s) => BookedSeat.fromJson(s as Map<String, dynamic>))
              .toList(),
      concessions:
          (data['concessions'] as List<dynamic>?)
              ?.map((c) => BookedConcession.fromJson(c as Map<String, dynamic>))
              .toList() ??
          [],
      subtotal: data['subtotal'] ?? 0,
      concessionTotal: data['concessionTotal'] ?? 0,
      totalAmount: data['totalAmount'] ?? 0,
      status: BookingStatus.values.firstWhere(
        (s) => s.name == data['status'],
        orElse: () => BookingStatus.pending,
      ),
      paymentId: data['paymentId'],
      qrCode: data['qrCode'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      expiresAt: (data['expiresAt'] as Timestamp).toDate(),
      confirmedAt:
          data['confirmedAt'] != null
              ? (data['confirmedAt'] as Timestamp).toDate()
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'showtimeId': showtimeId,
      'cinemaName': cinemaName,
      'screenName': screenName,
      'movieTitle': movieTitle,
      'moviePoster': moviePoster,
      'startTime': Timestamp.fromDate(startTime),
      'seats': seats.map((s) => s.toJson()).toList(),
      'concessions': concessions.map((c) => c.toJson()).toList(),
      'subtotal': subtotal,
      'concessionTotal': concessionTotal,
      'totalAmount': totalAmount,
      'status': status.name,
      if (paymentId != null) 'paymentId': paymentId,
      if (qrCode != null) 'qrCode': qrCode,
      'createdAt': Timestamp.fromDate(createdAt),
      'expiresAt': Timestamp.fromDate(expiresAt),
      if (confirmedAt != null) 'confirmedAt': Timestamp.fromDate(confirmedAt!),
    };
  }

  bool get isExpired => DateTime.now().isAfter(expiresAt);
  bool get isPending => status == BookingStatus.pending;
  bool get isConfirmed => status == BookingStatus.confirmed;
}
