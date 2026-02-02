import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:movie_app/modules/booking/models/showtime_model.dart';

/// Service để quản lý suất chiếu trong Firestore
class ShowtimeService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'showtimes';

  /// Lấy suất chiếu theo movie ID
  Future<List<Showtime>> getShowtimesByMovie(String movieId) async {
    try {
      final snapshot =
          await _firestore
              .collection(_collection)
              .where('movieId', isEqualTo: movieId)
              .where('status', isEqualTo: 'available')
              .orderBy('startTime')
              .get();
      return snapshot.docs.map((doc) => Showtime.fromFirestore(doc)).toList();
    } catch (e) {
      print('Error getting showtimes: $e');
      return [];
    }
  }

  /// Lấy suất chiếu theo nhiều tiêu chí
  Future<List<Showtime>> getShowtimes({
    String? movieId,
    String? cinemaId,
    String? date,
    String? format,
  }) async {
    try {
      Query query = _firestore.collection(_collection);

      if (movieId != null) {
        query = query.where('movieId', isEqualTo: movieId);
      }
      if (cinemaId != null) {
        query = query.where('cinemaId', isEqualTo: cinemaId);
      }
      if (date != null) {
        query = query.where('date', isEqualTo: date);
      }
      if (format != null) {
        query = query.where('format', isEqualTo: format);
      }

      query = query.where('status', isEqualTo: 'available');
      query = query.orderBy('startTime');

      final snapshot = await query.get();
      return snapshot.docs.map((doc) => Showtime.fromFirestore(doc)).toList();
    } catch (e) {
      print('Error getting showtimes: $e');
      return [];
    }
  }

  /// Lấy suất chiếu theo ID
  Future<Showtime?> getShowtimeById(String showtimeId) async {
    try {
      final doc =
          await _firestore.collection(_collection).doc(showtimeId).get();
      if (doc.exists) {
        return Showtime.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting showtime: $e');
      return null;
    }
  }

  /// Cập nhật số ghế còn trống
  Future<bool> updateAvailableSeats(
    String showtimeId,
    int availableSeats,
  ) async {
    try {
      await _firestore.collection(_collection).doc(showtimeId).update({
        'availableSeats': availableSeats,
        'status':
            availableSeats <= 0
                ? 'full'
                : availableSeats < 10
                ? 'almost_full'
                : 'available',
      });
      return true;
    } catch (e) {
      print('Error updating available seats: $e');
      return false;
    }
  }

  /// Tạo suất chiếu mới (admin)
  Future<String?> createShowtime(Showtime showtime) async {
    try {
      final docRef = await _firestore
          .collection(_collection)
          .add(showtime.toJson());
      return docRef.id;
    } catch (e) {
      print('Error creating showtime: $e');
      return null;
    }
  }

  /// Stream để theo dõi thay đổi của showtime
  Stream<Showtime?> watchShowtime(String showtimeId) {
    return _firestore.collection(_collection).doc(showtimeId).snapshots().map((
      doc,
    ) {
      if (doc.exists) {
        return Showtime.fromFirestore(doc);
      }
      return null;
    });
  }
}
