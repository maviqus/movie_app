import 'package:firebase_database/firebase_database.dart';

/// Service để quản lý khóa ghế tạm thời qua Realtime Database
class SeatService {
  final FirebaseDatabase _database = FirebaseDatabase.instance;
  final String _basePath = 'seat_locks';

  /// Khóa ghế cho booking
  Future<bool> lockSeats({
    required String showtimeId,
    required List<String> seatIds,
    required String userId,
    required String bookingId,
    int durationMinutes = 10,
  }) async {
    try {
      final ref = _database.ref('$_basePath/$showtimeId');
      final expiresAt =
          DateTime.now()
              .add(Duration(minutes: durationMinutes))
              .millisecondsSinceEpoch;

      // Kiểm tra xem ghế đã bị khóa chưa
      final snapshot = await ref.get();
      if (snapshot.exists) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        for (final seatId in seatIds) {
          if (data.containsKey(seatId)) {
            final seatLock = Map<String, dynamic>.from(data[seatId]);
            final lockExpiry = seatLock['expiresAt'] as int;
            // Nếu ghế đang bị khóa bởi người khác và chưa hết hạn
            if (seatLock['userId'] != userId &&
                lockExpiry > DateTime.now().millisecondsSinceEpoch) {
              print('Seat $seatId is already locked');
              return false;
            }
          }
        }
      }

      // Khóa tất cả ghế
      final updates = <String, dynamic>{};
      for (final seatId in seatIds) {
        updates['$showtimeId/$seatId'] = {
          'userId': userId,
          'bookingId': bookingId,
          'lockedAt': DateTime.now().millisecondsSinceEpoch,
          'expiresAt': expiresAt,
        };
      }

      await _database.ref(_basePath).update(updates);
      return true;
    } catch (e) {
      print('Error locking seats: $e');
      return false;
    }
  }

  /// Mở khóa ghế
  Future<bool> unlockSeats({
    required String showtimeId,
    required List<String> seatIds,
  }) async {
    try {
      final updates = <String, dynamic>{};
      for (final seatId in seatIds) {
        updates['$showtimeId/$seatId'] = null;
      }

      await _database.ref(_basePath).update(updates);
      return true;
    } catch (e) {
      print('Error unlocking seats: $e');
      return false;
    }
  }

  /// Lấy danh sách ghế đang bị khóa cho suất chiếu
  Future<Map<String, dynamic>> getLockedSeats(String showtimeId) async {
    try {
      final snapshot = await _database.ref('$_basePath/$showtimeId').get();
      if (snapshot.exists) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        final now = DateTime.now().millisecondsSinceEpoch;

        // Lọc ra chỉ những ghế chưa hết hạn
        final activeLocks = <String, dynamic>{};
        data.forEach((seatId, lockData) {
          final lock = Map<String, dynamic>.from(lockData);
          if (lock['expiresAt'] > now) {
            activeLocks[seatId] = lock;
          }
        });

        return activeLocks;
      }
      return {};
    } catch (e) {
      print('Error getting locked seats: $e');
      return {};
    }
  }

  /// Stream để theo dõi thay đổi ghế bị khóa real-time
  Stream<Map<String, dynamic>> watchLockedSeats(String showtimeId) {
    return _database.ref('$_basePath/$showtimeId').onValue.map((event) {
      if (event.snapshot.exists) {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);
        final now = DateTime.now().millisecondsSinceEpoch;

        // Lọc ra chỉ những ghế chưa hết hạn
        final activeLocks = <String, dynamic>{};
        data.forEach((seatId, lockData) {
          final lock = Map<String, dynamic>.from(lockData);
          if (lock['expiresAt'] > now) {
            activeLocks[seatId] = lock;
          }
        });

        return activeLocks;
      }
      return <String, dynamic>{};
    });
  }

  /// Gia hạn lock
  Future<bool> refreshLock({
    required String showtimeId,
    required List<String> seatIds,
    required String userId,
    int durationMinutes = 10,
  }) async {
    try {
      final expiresAt =
          DateTime.now()
              .add(Duration(minutes: durationMinutes))
              .millisecondsSinceEpoch;

      final updates = <String, dynamic>{};
      for (final seatId in seatIds) {
        updates['$showtimeId/$seatId/expiresAt'] = expiresAt;
      }

      await _database.ref(_basePath).update(updates);
      return true;
    } catch (e) {
      print('Error refreshing lock: $e');
      return false;
    }
  }
}
