import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:movie_app/modules/booking/models/showtime_model.dart';
import 'package:movie_app/modules/booking/models/cinema_model.dart';
import 'package:movie_app/modules/booking/data/mock_booking_data.dart';
import 'package:movie_app/routers/router_name.dart';
import 'package:provider/provider.dart';
import 'package:movie_app/modules/booking/providers/booking_provider.dart';

/// Màn hình chọn suất chiếu
class ShowtimeSelectionScreen extends StatefulWidget {
  final int movieId;
  final String movieTitle;
  final String moviePoster;

  const ShowtimeSelectionScreen({
    super.key,
    required this.movieId,
    required this.movieTitle,
    required this.moviePoster,
  });

  @override
  State<ShowtimeSelectionScreen> createState() =>
      _ShowtimeSelectionScreenState();
}

class _ShowtimeSelectionScreenState extends State<ShowtimeSelectionScreen> {
  List<Cinema> _cinemas = [];
  Map<String, List<Showtime>> _showtimesByCinema = {};
  bool _isLoading = true;
  String? _errorMessage;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Use mock data instead of Firebase
      await Future.delayed(
        const Duration(milliseconds: 500),
      ); // Simulate loading

      _cinemas = MockBookingData.mockCinemas;
      final showtimes = MockBookingData.getMockShowtimes(widget.movieId);

      // Filter by selected date
      final selectedDateOnly = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
      );

      final filteredShowtimes =
          showtimes.where((st) {
            final showtimeDate = DateTime(
              st.startTime.year,
              st.startTime.month,
              st.startTime.day,
            );
            return showtimeDate == selectedDateOnly;
          }).toList();

      // Group by cinema
      _showtimesByCinema = {};
      for (var showtime in filteredShowtimes) {
        if (!_showtimesByCinema.containsKey(showtime.cinemaId)) {
          _showtimesByCinema[showtime.cinemaId] = [];
        }
        _showtimesByCinema[showtime.cinemaId]!.add(showtime);
      }

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Không thể tải suất chiếu: $e';
        _isLoading = false;
      });
    }
  }

  /// Handle showtime selection with authentication check
  void _handleShowtimeSelection(
    BuildContext context,
    Showtime showtime,
    Cinema cinema,
    Screen screen,
  ) {
    final bookingProvider = Provider.of<BookingProvider>(
      context,
      listen: false,
    );

    // Check if user is authenticated
    if (!bookingProvider.isAuthenticated) {
      _showSignInDialog(context, showtime, cinema, screen);
      return;
    }

    // Proceed to seat selection
    Navigator.pushNamed(
      context,
      RouterName.bookingSeatSelection,
      arguments: {
        'showtime': showtime,
        'cinema': cinema,
        'screen': screen,
        'movieTitle': widget.movieTitle,
        'moviePoster': widget.moviePoster,
      },
    );
  }

  /// Show sign in dialog for guest users
  void _showSignInDialog(
    BuildContext context,
    Showtime showtime,
    Cinema cinema,
    Screen screen,
  ) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: const Color(0xff1F222A),
            title: Text(
              'Yêu cầu đăng nhập',
              style: GoogleFonts.urbanist(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Text(
              'Bạn cần đăng nhập để đặt vé xem phim.',
              style: GoogleFonts.urbanist(color: Colors.white70),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Hủy',
                  style: GoogleFonts.urbanist(color: Colors.white70),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context); // Close dialog
                  Navigator.pushNamed(context, RouterName.login);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xffE21221),
                ),
                child: Text(
                  'Đăng nhập',
                  style: GoogleFonts.urbanist(color: Colors.white),
                ),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff181A20),
      appBar: AppBar(
        backgroundColor: const Color(0xff181A20),
        title: Text(
          'Chọn suất chiếu',
          style: GoogleFonts.urbanist(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // Date selector
          _buildDateSelector(),

          // Showtimes list
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildDateSelector() {
    return Container(
      height: 80.h,
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        itemCount: 7, // Next 7 days
        itemBuilder: (context, index) {
          final date = DateTime.now().add(Duration(days: index));
          final isSelected =
              DateFormat('yyyy-MM-dd').format(date) ==
              DateFormat('yyyy-MM-dd').format(_selectedDate);

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedDate = date;
              });
              _loadData();
            },
            child: Container(
              width: 70.w,
              margin: EdgeInsets.only(right: 12.w),
              decoration: BoxDecoration(
                color:
                    isSelected
                        ? const Color(0xffE21221)
                        : const Color(0xff1F222A),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? const Color(0xffE21221) : Colors.white24,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('EEE').format(date),
                    style: GoogleFonts.urbanist(
                      color: isSelected ? Colors.white : Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    DateFormat('dd').format(date),
                    style: GoogleFonts.urbanist(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _errorMessage!,
              style: GoogleFonts.urbanist(color: Colors.white70),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16.h),
            ElevatedButton(onPressed: _loadData, child: const Text('Thử lại')),
          ],
        ),
      );
    }

    if (_showtimesByCinema.isEmpty) {
      return Center(
        child: Text(
          'Không có suất chiếu nào',
          style: GoogleFonts.urbanist(color: Colors.white70, fontSize: 16),
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16.w),
      itemCount: _cinemas.length,
      itemBuilder: (context, index) {
        final cinema = _cinemas[index];
        final showtimes = _showtimesByCinema[cinema.id] ?? [];

        if (showtimes.isEmpty) return const SizedBox.shrink();

        return _buildCinemaCard(cinema, showtimes);
      },
    );
  }

  Widget _buildCinemaCard(Cinema cinema, List<Showtime> showtimes) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xff1F222A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            cinema.name,
            style: GoogleFonts.urbanist(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            cinema.location,
            style: GoogleFonts.urbanist(color: Colors.white70, fontSize: 12),
          ),
          SizedBox(height: 12.h),
          // Group by format
          ...showtimes.map((s) => s.format).toSet().map((format) {
            final formatShowtimes =
                showtimes.where((s) => s.format == format).toList();
            return _buildFormatSection(format, formatShowtimes, cinema);
          }),
        ],
      ),
    );
  }

  Widget _buildFormatSection(
    String format,
    List<Showtime> showtimes,
    Cinema cinema,
  ) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            format,
            style: GoogleFonts.urbanist(
              color: const Color(0xffE21221),
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children:
                showtimes.map((showtime) {
                  final screen = cinema.screens.firstWhere(
                    (s) => s.id == showtime.screenId,
                    orElse: () => cinema.screens.first,
                  );

                  return GestureDetector(
                    onTap:
                        () => _handleShowtimeSelection(
                          context,
                          showtime,
                          cinema,
                          screen,
                        ),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 8.h,
                      ),
                      decoration: BoxDecoration(
                        color:
                            showtime.availableSeats > 0
                                ? const Color(0xff35383F)
                                : Colors.grey.shade800,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color:
                              showtime.availableSeats > 0
                                  ? Colors.white24
                                  : Colors.grey.shade700,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            DateFormat('HH:mm').format(showtime.startTime),
                            style: GoogleFonts.urbanist(
                              color:
                                  showtime.availableSeats > 0
                                      ? Colors.white
                                      : Colors.grey.shade600,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (showtime.availableSeats <= 10 &&
                              showtime.availableSeats > 0)
                            Text(
                              '${showtime.availableSeats} ghế',
                              style: GoogleFonts.urbanist(
                                color: Colors.orange,
                                fontSize: 10,
                              ),
                            ),
                          if (showtime.availableSeats == 0)
                            Text(
                              'Hết vé',
                              style: GoogleFonts.urbanist(
                                color: Colors.grey.shade600,
                                fontSize: 10,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
          ),
        ],
      ),
    );
  }
}
