import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:movie_app/modules/booking/models/booking_model.dart';
import 'package:movie_app/modules/booking/services/seat_service.dart';
import 'package:movie_app/modules/booking/services/showtime_service.dart';

/// Service để quản lý đơn đặt vé
class BookingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final String _collection = 'bookings';
  final String _seatsCollection = 'seats';

  final SeatService _seatService = SeatService();
  final ShowtimeService _showtimeService = ShowtimeService();

  /// Tạo booking mới
  Future<String?> createBooking(Booking booking) async {
    try {
      // Lưu booking vào Firestore
      final docRef = await _firestore
          .collection(_collection)
          .add(booking.toJson());

      // Khóa ghế trong Realtime Database
      final seatIds = booking.seats.map((s) => s.seatId).toList();
      await _seatService.lockSeats(
        showtimeId: booking.showtimeId,
        seatIds: seatIds,
        userId: booking.userId,
        bookingId: docRef.id,
        durationMinutes: 10,
      );

      return docRef.id;
    } catch (e) {
      print('Error creating booking: $e');
      return null;
    }
  }

  /// Xác nhận booking sau khi thanh toán thành công
  Future<bool> confirmBooking({
    required String bookingId,
    required String paymentId,
    String? qrCode,
  }) async {
    try {
      final booking = await getBookingById(bookingId);
      if (booking == null) return false;

      // Cập nhật status booking
      await _firestore.collection(_collection).doc(bookingId).update({
        'status': BookingStatus.confirmed.name,
        'paymentId': paymentId,
        if (qrCode != null) 'qrCode': qrCode,
        'confirmedAt': Timestamp.now(),
      });

      // Lưu ghế đã bán vào collection seats
      final seatIds = booking.seats.map((s) => s.seatId).toList();
      await _addSoldSeats(booking.showtimeId, seatIds);

      // Mở khóa ghế trong Realtime DB (vì đã bán)
      await _seatService.unlockSeats(
        showtimeId: booking.showtimeId,
        seatIds: seatIds,
      );

      // Cập nhật số ghế còn trống của showtime
      final showtime = await _showtimeService.getShowtimeById(
        booking.showtimeId,
      );
      if (showtime != null) {
        await _showtimeService.updateAvailableSeats(
          booking.showtimeId,
          showtime.availableSeats - seatIds.length,
        );
      }

      return true;
    } catch (e) {
      print('Error confirming booking: $e');
      return false;
    }
  }

  /// Hủy booking
  Future<bool> cancelBooking(String bookingId) async {
    try {
      final booking = await getBookingById(bookingId);
      if (booking == null) return false;

      // Cập nhật status
      await _firestore.collection(_collection).doc(bookingId).update({
        'status': BookingStatus.cancelled.name,
      });

      // Mở khóa ghế
      if (booking.status == BookingStatus.pending) {
        final seatIds = booking.seats.map((s) => s.seatId).toList();
        await _seatService.unlockSeats(
          showtimeId: booking.showtimeId,
          seatIds: seatIds,
        );
      }

      return true;
    } catch (e) {
      print('Error cancelling booking: $e');
      return false;
    }
  }

  /// Đánh dấu booking hết hạn
  Future<bool> expireBooking(String bookingId) async {
    try {
      final booking = await getBookingById(bookingId);
      if (booking == null) return false;

      await _firestore.collection(_collection).doc(bookingId).update({
        'status': BookingStatus.expired.name,
      });

      // Mở khóa ghế
      final seatIds = booking.seats.map((s) => s.seatId).toList();
      await _seatService.unlockSeats(
        showtimeId: booking.showtimeId,
        seatIds: seatIds,
      );

      return true;
    } catch (e) {
      print('Error expiring booking: $e');
      return false;
    }
  }

  /// Lấy booking theo ID
  Future<Booking?> getBookingById(String bookingId) async {
    try {
      final doc = await _firestore.collection(_collection).doc(bookingId).get();
      if (doc.exists) {
        return Booking.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting booking: $e');
      return null;
    }
  }

  /// Lấy danh sách booking của user
  Future<List<Booking>> getUserBookings({String? userId}) async {
    try {
      final uid = userId ?? _auth.currentUser?.uid;
      if (uid == null) return [];

      final snapshot =
          await _firestore
              .collection(_collection)
              .where('userId', isEqualTo: uid)
              .orderBy('createdAt', descending: true)
              .get();

      return snapshot.docs.map((doc) => Booking.fromFirestore(doc)).toList();
    } catch (e) {
      print('Error getting user bookings: $e');
      return [];
    }
  }

  /// Lấy danh sách ghế đã bán cho suất chiếu
  Future<List<String>> getSoldSeats(String showtimeId) async {
    try {
      final doc =
          await _firestore.collection(_seatsCollection).doc(showtimeId).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        return List<String>.from(data['soldSeats'] ?? []);
      }
      return [];
    } catch (e) {
      print('Error getting sold seats: $e');
      return [];
    }
  }

  /// Thêm ghế đã bán
  Future<void> _addSoldSeats(String showtimeId, List<String> seatIds) async {
    try {
      final docRef = _firestore.collection(_seatsCollection).doc(showtimeId);
      final doc = await docRef.get();

      if (doc.exists) {
        await docRef.update({'soldSeats': FieldValue.arrayUnion(seatIds)});
      } else {
        await docRef.set({'showtimeId': showtimeId, 'soldSeats': seatIds});
      }
    } catch (e) {
      print('Error adding sold seats: $e');
    }
  }

  /// Stream để theo dõi thay đổi booking
  Stream<Booking?> watchBooking(String bookingId) {
    return _firestore.collection(_collection).doc(bookingId).snapshots().map((
      doc,
    ) {
      if (doc.exists) {
        return Booking.fromFirestore(doc);
      }
      return null;
    });
  }
}
