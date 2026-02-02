import 'dart:async';
import 'package:flutter/material.dart';
import 'package:movie_app/modules/booking/models/seat_model.dart';
import 'package:movie_app/modules/booking/models/cinema_model.dart';
import 'package:movie_app/modules/booking/models/showtime_model.dart';
import 'package:movie_app/modules/booking/services/seat_service.dart';
import 'package:movie_app/modules/booking/services/booking_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Provider quản lý trạng thái ghế real-time
class SeatProvider with ChangeNotifier {
  final SeatService _seatService = SeatService();
  final BookingService _bookingService = BookingService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<Seat> _seats = [];
  Set<String> _lockedSeats = {}; // Ghế đang bị người khác giữ
  Set<String> _soldSeats = {}; // Ghế đã bán
  StreamSubscription? _lockedSeatsSubscription;
  bool _isLoading = false;

  List<Seat> get seats => _seats;
  bool get isLoading => _isLoading;

  /// Khởi tạo sơ đồ ghế từ screen layout
  Future<void> initializeSeats({
    required Screen screen,
    required Showtime showtime,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final seatLayout = screen.seatLayout;
      final prices = showtime.prices;
      final List<Seat> allSeats = [];

      // Lấy danh sách ghế đã bán
      final soldSeatIds = await _bookingService.getSoldSeats(showtime.id);
      _soldSeats = soldSeatIds.toSet();

      // Tạo danh sách ghế
      for (int rowIndex = 0; rowIndex < seatLayout.rows.length; rowIndex++) {
        final row = seatLayout.rows[rowIndex];
        for (int col = 1; col <= seatLayout.columns; col++) {
          final seatId = '$row$col';

          // Kiểm tra xem ghế có bị disabled không
          if (seatLayout.disabledSeats.contains(seatId)) {
            allSeats.add(
              Seat(
                id: seatId,
                row: row,
                column: col,
                type: SeatType.regular,
                status: SeatStatus.available,
                price: 0,
                isDisabled: true,
              ),
            );
            continue;
          }

          // Xác định loại ghế
          final seatType = _getSeatType(seatId, seatLayout.seatTypes);
          final price = prices[seatType.name] ?? 0;

          // Xác định trạng thái
          SeatStatus status;
          if (_soldSeats.contains(seatId)) {
            status = SeatStatus.sold;
          } else {
            status = SeatStatus.available;
          }

          allSeats.add(
            Seat(
              id: seatId,
              row: row,
              column: col,
              type: seatType,
              status: status,
              price: price,
            ),
          );
        }
      }

      _seats = allSeats;

      // Subscribe to locked seats stream
      _subscribeToLockedSeats(showtime.id);
    } catch (e) {
      print('Error initializing seats: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Xác định loại ghế từ seatTypes mapping
  SeatType _getSeatType(String seatId, Map<String, String> seatTypes) {
    for (final entry in seatTypes.entries) {
      if (_isInRange(seatId, entry.key)) {
        switch (entry.value.toLowerCase()) {
          case 'vip':
            return SeatType.vip;
          case 'couple':
            return SeatType.couple;
          default:
            return SeatType.regular;
        }
      }
    }
    return SeatType.regular;
  }

  /// Kiểm tra xem seatId có nằm trong range không (ví dụ: "A1-A20")
  bool _isInRange(String seatId, String range) {
    if (range.contains('-')) {
      final parts = range.split('-');
      if (parts.length == 2) {
        final start = parts[0];
        final end = parts[1];

        // So sánh đơn giản theo string
        return seatId.compareTo(start) >= 0 && seatId.compareTo(end) <= 0;
      }
    }
    // Single seat
    return seatId == range;
  }

  /// Subscribe to locked seats stream
  void _subscribeToLockedSeats(String showtimeId) {
    _lockedSeatsSubscription?.cancel();

    _lockedSeatsSubscription = _seatService.watchLockedSeats(showtimeId).listen(
      (locks) {
        final userId = _auth.currentUser?.uid;
        _lockedSeats.clear();

        locks.forEach((seatId, lockData) {
          // Chỉ đánh dấu locked nếu không phải ghế của mình
          if (lockData['userId'] != userId) {
            _lockedSeats.add(seatId);
          }
        });

        // Cập nhật trạng thái ghế
        _updateSeatStatuses();
      },
    );
  }

  /// Cập nhật trạng thái ghế
  void _updateSeatStatuses() {
    for (int i = 0; i < _seats.length; i++) {
      final seat = _seats[i];

      if (seat.isDisabled) continue;
      if (_soldSeats.contains(seat.id)) {
        _seats[i] = seat.copyWith(status: SeatStatus.sold);
      } else if (_lockedSeats.contains(seat.id)) {
        _seats[i] = seat.copyWith(status: SeatStatus.locked);
      } else if (seat.status != SeatStatus.selected) {
        _seats[i] = seat.copyWith(status: SeatStatus.available);
      }
    }

    notifyListeners();
  }

  /// Toggle seat selection
  void toggleSeat(Seat seat) {
    final index = _seats.indexWhere((s) => s.id == seat.id);
    if (index >= 0) {
      final currentSeat = _seats[index];

      if (currentSeat.status == SeatStatus.available) {
        _seats[index] = currentSeat.copyWith(status: SeatStatus.selected);
      } else if (currentSeat.status == SeatStatus.selected) {
        _seats[index] = currentSeat.copyWith(status: SeatStatus.available);
      }

      notifyListeners();
    }
  }

  /// Get selected seats
  List<Seat> getSelectedSeats() {
    return _seats.where((s) => s.status == SeatStatus.selected).toList();
  }

  /// Clear selections
  void clearSelections() {
    for (int i = 0; i < _seats.length; i++) {
      if (_seats[i].status == SeatStatus.selected) {
        _seats[i] = _seats[i].copyWith(status: SeatStatus.available);
      }
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _lockedSeatsSubscription?.cancel();
    super.dispose();
  }
}
