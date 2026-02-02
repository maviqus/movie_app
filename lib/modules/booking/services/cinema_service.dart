import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:movie_app/modules/booking/models/cinema_model.dart';

/// Service để quản lý rạp chiếu trong Firestore
class CinemaService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'cinemas';

  /// Lấy tất cả rạp chiếu
  Future<List<Cinema>> getAllCinemas() async {
    try {
      final snapshot = await _firestore.collection(_collection).get();
      return snapshot.docs.map((doc) => Cinema.fromFirestore(doc)).toList();
    } catch (e) {
      print('Error getting cinemas: $e');
      return [];
    }
  }

  /// Lấy rạp theo ID
  Future<Cinema?> getCinemaById(String cinemaId) async {
    try {
      final doc = await _firestore.collection(_collection).doc(cinemaId).get();
      if (doc.exists) {
        return Cinema.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting cinema: $e');
      return null;
    }
  }

  /// Lấy rạp theo thành phố
  Future<List<Cinema>> getCinemasByCity(String city) async {
    try {
      final snapshot =
          await _firestore
              .collection(_collection)
              .where('city', isEqualTo: city)
              .get();
      return snapshot.docs.map((doc) => Cinema.fromFirestore(doc)).toList();
    } catch (e) {
      print('Error getting cinemas by city: $e');
      return [];
    }
  }

  /// Tạo rạp mới (admin)
  Future<String?> createCinema(Cinema cinema) async {
    try {
      final docRef = await _firestore
          .collection(_collection)
          .add(cinema.toJson());
      return docRef.id;
    } catch (e) {
      print('Error creating cinema: $e');
      return null;
    }
  }

  /// Cập nhật rạp (admin)
  Future<bool> updateCinema(String cinemaId, Cinema cinema) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(cinemaId)
          .update(cinema.toJson());
      return true;
    } catch (e) {
      print('Error updating cinema: $e');
      return false;
    }
  }
}
