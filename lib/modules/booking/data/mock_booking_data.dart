import 'package:movie_app/modules/booking/models/showtime_model.dart';
import 'package:movie_app/modules/booking/models/cinema_model.dart';

/// Mock data provider cho booking system (thay thế Firebase)
class MockBookingData {
  // Mock cinemas
  static final List<Cinema> mockCinemas = [
    Cinema(
      id: 'cinema_1',
      name: 'CGV Vincom Center',
      location: 'Tầng 5, Vincom Center, Quận 1, TP.HCM',
      city: 'Ho Chi Minh',
      screens: [
        Screen(
          id: 'screen_1',
          name: 'Phòng 1',
          capacity: 120,
          seatLayout: SeatLayout(
            rows: ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H'],
            columns: 12,
            seatTypes: {'A-F': 'regular', 'G-H': 'vip'},
            disabledSeats: ['A6', 'A7'],
          ),
        ),
      ],
    ),
    Cinema(
      id: 'cinema_2',
      name: 'Lotte Cinema Diamond',
      location: 'Tầng 3, Diamond Plaza, Quận 1, TP.HCM',
      city: 'Ho Chi Minh',
      screens: [
        Screen(
          id: 'screen_2',
          name: 'Phòng 2',
          capacity: 100,
          seatLayout: SeatLayout(
            rows: ['A', 'B', 'C', 'D', 'E', 'F'],
            columns: 10,
            seatTypes: {'A-D': 'regular', 'E-F': 'vip'},
            disabledSeats: [],
          ),
        ),
      ],
    ),
  ];

  // Generate mock showtimes for a movie
  static List<Showtime> getMockShowtimes(int movieId) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));

    return [
      // Cinema 1 - Hôm nay
      Showtime(
        id: 'st_1',
        movieId: movieId.toString(),
        cinemaId: 'cinema_1',
        screenId: 'screen_1',
        startTime: today.add(const Duration(hours: 14)),
        endTime: today.add(const Duration(hours: 16, minutes: 30)),
        date:
            '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}',
        format: '2D',
        language: 'Vietsub',
        prices: {'regular': 80000, 'vip': 120000},
        availableSeats: 95,
        status: 'available',
      ),
      Showtime(
        id: 'st_2',
        movieId: movieId.toString(),
        cinemaId: 'cinema_1',
        screenId: 'screen_1',
        startTime: today.add(const Duration(hours: 18)),
        endTime: today.add(const Duration(hours: 20, minutes: 30)),
        date:
            '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}',
        format: '2D',
        language: 'Vietsub',
        prices: {'regular': 90000, 'vip': 130000},
        availableSeats: 45,
        status: 'available',
      ),
      Showtime(
        id: 'st_3',
        movieId: movieId.toString(),
        cinemaId: 'cinema_1',
        screenId: 'screen_1',
        startTime: today.add(const Duration(hours: 21)),
        endTime: today.add(const Duration(hours: 23, minutes: 30)),
        date:
            '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}',
        format: '3D',
        language: 'Vietsub',
        prices: {'regular': 120000, 'vip': 160000},
        availableSeats: 78,
        status: 'available',
      ),
      // Cinema 2 - Hôm nay
      Showtime(
        id: 'st_4',
        movieId: movieId.toString(),
        cinemaId: 'cinema_2',
        screenId: 'screen_2',
        startTime: today.add(const Duration(hours: 15)),
        endTime: today.add(const Duration(hours: 17, minutes: 30)),
        date:
            '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}',
        format: '2D',
        language: 'Vietsub',
        prices: {'regular': 85000, 'vip': 125000},
        availableSeats: 62,
        status: 'available',
      ),
      Showtime(
        id: 'st_5',
        movieId: movieId.toString(),
        cinemaId: 'cinema_2',
        screenId: 'screen_2',
        startTime: today.add(const Duration(hours: 19, minutes: 30)),
        endTime: today.add(const Duration(hours: 22)),
        date:
            '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}',
        format: 'IMAX',
        language: 'Vietsub',
        prices: {'regular': 150000, 'vip': 200000},
        availableSeats: 25,
        status: 'available',
      ),
      // Ngày mai
      Showtime(
        id: 'st_6',
        movieId: movieId.toString(),
        cinemaId: 'cinema_1',
        screenId: 'screen_1',
        startTime: tomorrow.add(const Duration(hours: 14)),
        endTime: tomorrow.add(const Duration(hours: 16, minutes: 30)),
        date:
            '${tomorrow.year}-${tomorrow.month.toString().padLeft(2, '0')}-${tomorrow.day.toString().padLeft(2, '0')}',
        format: '2D',
        language: 'Vietsub',
        prices: {'regular': 80000, 'vip': 120000},
        availableSeats: 110,
        status: 'available',
      ),
      Showtime(
        id: 'st_7',
        movieId: movieId.toString(),
        cinemaId: 'cinema_1',
        screenId: 'screen_1',
        startTime: tomorrow.add(const Duration(hours: 20)),
        endTime: tomorrow.add(const Duration(hours: 22, minutes: 30)),
        date:
            '${tomorrow.year}-${tomorrow.month.toString().padLeft(2, '0')}-${tomorrow.day.toString().padLeft(2, '0')}',
        format: '3D',
        language: 'Vietsub',
        prices: {'regular': 120000, 'vip': 160000},
        availableSeats: 105,
        status: 'available',
      ),
    ];
  }

  // Get cinema by ID
  static Cinema? getCinemaById(String cinemaId) {
    try {
      return mockCinemas.firstWhere((c) => c.id == cinemaId);
    } catch (e) {
      return null;
    }
  }

  // Get screen by cinema and screen ID
  static Screen? getScreen(String cinemaId, String screenId) {
    try {
      final cinema = getCinemaById(cinemaId);
      if (cinema == null) return null;
      return cinema.screens.firstWhere((s) => s.id == screenId);
    } catch (e) {
      return null;
    }
  }
}
