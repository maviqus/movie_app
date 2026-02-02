import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:movie_app/modules/booking/models/concession_model.dart';

/// Service để quản lý combo bắp nước
class ConcessionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'concessions';

  /// Lấy tất cả combo có sẵn
  Future<List<Concession>> getAllConcessions() async {
    try {
      final snapshot =
          await _firestore
              .collection(_collection)
              .where('available', isEqualTo: true)
              .get();
      return snapshot.docs.map((doc) => Concession.fromFirestore(doc)).toList();
    } catch (e) {
      print('Error getting concessions: $e');
      return [];
    }
  }

  /// Lấy combo theo category
  Future<List<Concession>> getConcessionsByCategory(String category) async {
    try {
      final snapshot =
          await _firestore
              .collection(_collection)
              .where('category', isEqualTo: category)
              .where('available', isEqualTo: true)
              .get();
      return snapshot.docs.map((doc) => Concession.fromFirestore(doc)).toList();
    } catch (e) {
      print('Error getting concessions by category: $e');
      return [];
    }
  }

  /// Lấy combo theo ID
  Future<Concession?> getConcessionById(String concessionId) async {
    try {
      final doc =
          await _firestore.collection(_collection).doc(concessionId).get();
      if (doc.exists) {
        return Concession.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting concession: $e');
      return null;
    }
  }

  /// Tạo combo mới (admin)
  Future<String?> createConcession(Concession concession) async {
    try {
      final docRef = await _firestore
          .collection(_collection)
          .add(concession.toJson());
      return docRef.id;
    } catch (e) {
      print('Error creating concession: $e');
      return null;
    }
  }

  /// Cập nhật combo (admin)
  Future<bool> updateConcession(
    String concessionId,
    Concession concession,
  ) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(concessionId)
          .update(concession.toJson());
      return true;
    } catch (e) {
      print('Error updating concession: $e');
      return false;
    }
  }
}
