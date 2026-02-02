import 'dart:async';
import 'package:flutter/material.dart';
import 'package:movie_app/modules/booking/models/showtime_model.dart';
import 'package:movie_app/modules/booking/models/seat_model.dart';
import 'package:movie_app/modules/booking/models/concession_model.dart';
import 'package:movie_app/modules/booking/models/booking_model.dart';
import 'package:movie_app/modules/booking/models/cinema_model.dart';
import 'package:movie_app/modules/booking/services/booking_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Provider quản lý toàn bộ booking flow
class BookingProvider with ChangeNotifier {
  final BookingService _bookingService = BookingService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Selected data
  Showtime? _selectedShowtime;
  Cinema? _selectedCinema;
  Screen? _selectedScreen;
  String? _movieTitle;
  String? _moviePoster;
  List<Seat> _selectedSeats = [];
  List<BookedConcession> _selectedConcessions = [];

  // Booking info
  String? _currentBookingId;
  Booking? _currentBooking;

  // Timer
  Timer? _countdownTimer;
  int _remainingSeconds = 600; // 10 phút = 600 giây

  // Loading states
  bool _isCreatingBooking = false;
  bool _isConfirmingPayment = false;

  // Getters
  Showtime? get selectedShowtime => _selectedShowtime;
  Cinema? get selectedCinema => _selectedCinema;
  Screen? get selectedScreen => _selectedScreen;
  String? get movieTitle => _movieTitle;
  String? get moviePoster => _moviePoster;
  List<Seat> get selectedSeats => _selectedSeats;
  List<BookedConcession> get selectedConcessions => _selectedConcessions;
  String? get currentBookingId => _currentBookingId;
  Booking? get currentBooking => _currentBooking;
  int get remainingSeconds => _remainingSeconds;
  bool get isCreatingBooking => _isCreatingBooking;
  bool get isConfirmingPayment => _isConfirmingPayment;

  /// Check if user is authenticated
  bool get isAuthenticated => _auth.currentUser != null;

  /// Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  // Computed values
  int get subtotal => _selectedSeats.fold(0, (sum, seat) => sum + seat.price);

  int get concessionTotal =>
      _selectedConcessions.fold(0, (sum, item) => sum + item.total);

  int get totalAmount => subtotal + concessionTotal;

  bool get hasExpired => _remainingSeconds <= 0;

  String get formattedTime {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  /// Set movie info
  void setMovieInfo(String title, String poster) {
    _movieTitle = title;
    _moviePoster = poster;
    notifyListeners();
  }

  /// Set showtime
  void setShowtime(Showtime showtime, Cinema cinema, Screen screen) {
    _selectedShowtime = showtime;
    _selectedCinema = cinema;
    _selectedScreen = screen;
    notifyListeners();
  }

  /// Add/remove seat
  void toggleSeat(Seat seat) {
    final index = _selectedSeats.indexWhere((s) => s.id == seat.id);
    if (index >= 0) {
      _selectedSeats.removeAt(index);
    } else {
      _selectedSeats.add(seat);
    }
    notifyListeners();
  }

  /// Clear selected seats
  void clearSeats() {
    _selectedSeats.clear();
    notifyListeners();
  }

  /// Add/update concession
  void updateConcession(Concession concession, int quantity) {
    final index = _selectedConcessions.indexWhere((c) => c.id == concession.id);

    if (quantity == 0) {
      if (index >= 0) {
        _selectedConcessions.removeAt(index);
      }
    } else {
      final bookedConcession = BookedConcession(
        id: concession.id,
        name: concession.name,
        quantity: quantity,
        price: concession.price,
      );

      if (index >= 0) {
        _selectedConcessions[index] = bookedConcession;
      } else {
        _selectedConcessions.add(bookedConcession);
      }
    }
    notifyListeners();
  }

  /// Get concession quantity
  int getConcessionQuantity(String concessionId) {
    final concession = _selectedConcessions.firstWhere(
      (c) => c.id == concessionId,
      orElse: () => BookedConcession(id: '', name: '', quantity: 0, price: 0),
    );
    return concession.quantity;
  }

  /// Create booking
  Future<bool> createBooking() async {
    if (_selectedShowtime == null ||
        _selectedCinema == null ||
        _selectedScreen == null ||
        _movieTitle == null) {
      return false;
    }

    _isCreatingBooking = true;
    notifyListeners();

    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      final now = DateTime.now();
      final booking = Booking(
        id: '',
        userId: user.uid,
        showtimeId: _selectedShowtime!.id,
        cinemaName: _selectedCinema!.name,
        screenName: _selectedScreen!.name,
        movieTitle: _movieTitle!,
        moviePoster: _moviePoster ?? '',
        startTime: _selectedShowtime!.startTime,
        seats:
            _selectedSeats
                .map(
                  (s) => BookedSeat(
                    seatId: s.id,
                    type: s.type.name,
                    price: s.price,
                  ),
                )
                .toList(),
        concessions: _selectedConcessions,
        subtotal: subtotal,
        concessionTotal: concessionTotal,
        totalAmount: totalAmount,
        status: BookingStatus.pending,
        createdAt: now,
        expiresAt: now.add(const Duration(minutes: 10)),
      );

      final bookingId = await _bookingService.createBooking(booking);
      if (bookingId != null) {
        _currentBookingId = bookingId;
        _startCountdown();
        return true;
      }
      return false;
    } catch (e) {
      print('Error creating booking: $e');
      return false;
    } finally {
      _isCreatingBooking = false;
      notifyListeners();
    }
  }

  /// Start countdown timer
  void _startCountdown() {
    _remainingSeconds = 600; // Reset to 10 minutes
    _countdownTimer?.cancel();

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        _remainingSeconds--;
        notifyListeners();
      } else {
        timer.cancel();
        _handleExpiration();
      }
    });
  }

  /// Handle booking expiration
  Future<void> _handleExpiration() async {
    if (_currentBookingId != null) {
      await _bookingService.expireBooking(_currentBookingId!);
    }
    notifyListeners();
  }

  /// Confirm payment
  Future<bool> confirmPayment(String paymentId, {String? qrCode}) async {
    if (_currentBookingId == null) return false;

    _isConfirmingPayment = true;
    notifyListeners();

    try {
      final success = await _bookingService.confirmBooking(
        bookingId: _currentBookingId!,
        paymentId: paymentId,
        qrCode: qrCode,
      );

      if (success) {
        _countdownTimer?.cancel();
      }

      return success;
    } catch (e) {
      print('Error confirming payment: $e');
      return false;
    } finally {
      _isConfirmingPayment = false;
      notifyListeners();
    }
  }

  /// Reset booking
  void reset() {
    _selectedShowtime = null;
    _selectedCinema = null;
    _selectedScreen = null;
    _movieTitle = null;
    _moviePoster = null;
    _selectedSeats.clear();
    _selectedConcessions.clear();
    _currentBookingId = null;
    _currentBooking = null;
    _countdownTimer?.cancel();
    _remainingSeconds = 600;
    notifyListeners();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }
}
