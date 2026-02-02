import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:movie_app/modules/booking/models/showtime_model.dart';
import 'package:movie_app/modules/booking/models/cinema_model.dart';
import 'package:movie_app/modules/booking/providers/seat_provider.dart';
import 'package:movie_app/modules/booking/providers/booking_provider.dart';
import 'package:movie_app/modules/booking/widgets/seat_widget.dart';

/// Màn hình chọn ghế ngồi với real-time updates
class SeatSelectionScreen extends StatefulWidget {
  final Showtime showtime;
  final Cinema cinema;
  final Screen screen;
  final String movieTitle;
  final String moviePoster;

  const SeatSelectionScreen({
    super.key,
    required this.showtime,
    required this.cinema,
    required this.screen,
    required this.movieTitle,
    required this.moviePoster,
  });

  @override
  State<SeatSelectionScreen> createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  SeatProvider? _seatProvider;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final bookingProvider = context.read<BookingProvider>();
      bookingProvider.setMovieInfo(widget.movieTitle, widget.moviePoster);
      bookingProvider.setShowtime(
        widget.showtime,
        widget.cinema,
        widget.screen,
      );

      final seatProvider = context.read<SeatProvider>();
      seatProvider.initializeSeats(
        screen: widget.screen,
        showtime: widget.showtime,
      );
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Save reference for cleanup in dispose - only once
    if (_seatProvider == null) {
      _seatProvider = context.read<SeatProvider>();
    }
  }

  // Removed dispose cleanup - it causes setState during widget unmount errors
  // Seats are automatically cleared when user re-initializes the screen

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff181A20),
      appBar: AppBar(
        backgroundColor: const Color(0xff181A20),
        title: Text(
          'Chọn ghế',
          style: GoogleFonts.urbanist(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Consumer2<SeatProvider, BookingProvider>(
        builder: (context, seatProvider, bookingProvider, _) {
          if (seatProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              // Màn hình (Screen)
              Container(
                margin: EdgeInsets.symmetric(horizontal: 40.w, vertical: 20.h),
                padding: EdgeInsets.symmetric(vertical: 8.h),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    'Màn hình',
                    style: GoogleFonts.urbanist(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),

              // Sơ đồ ghế
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(children: _buildSeatGrid(seatProvider)),
                ),
              ),

              // Legend
              _buildLegend(),

              // Bottom bar
              _buildBottomBar(bookingProvider, seatProvider),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _buildSeatGrid(SeatProvider seatProvider) {
    final rows = widget.screen.seatLayout.rows;

    return rows.map((row) {
      final rowSeats =
          seatProvider.seats.where((seat) => seat.row == row).toList()
            ..sort((a, b) => a.column.compareTo(b.column));

      return Padding(
        padding: EdgeInsets.only(bottom: 8.h),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Row label
              SizedBox(
                width: 24.w,
                child: Text(
                  row,
                  style: GoogleFonts.urbanist(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(width: 8.w),
              // Seats
              ...rowSeats.map((seat) {
                return Padding(
                  padding: EdgeInsets.only(right: 4.w),
                  child: SeatWidget(
                    seat: seat,
                    size: 24.w, // Reduced from 32 to 24
                    onTap: () {
                      seatProvider.toggleSeat(seat);
                      context.read<BookingProvider>().toggleSeat(seat);
                    },
                  ),
                );
              }),
            ],
          ),
        ),
      );
    }).toList();
  }

  Widget _buildLegend() {
    return Container(
      padding: EdgeInsets.all(16.w),
      color: const Color(0xff1F222A),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _legendItem('Trống', Colors.white, Colors.grey.shade700),
          _legendItem('Đã chọn', const Color(0xffE21221), Colors.white),
          _legendItem('Đang giữ', Colors.amber, Colors.black),
          _legendItem('Đã bán', Colors.grey.shade500, Colors.white),
        ],
      ),
    );
  }

  Widget _legendItem(String label, Color bg, Color iconColor) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 20.w,
          height: 20.w,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Icon(Icons.chair_alt, size: 12, color: iconColor),
        ),
        SizedBox(width: 4.w),
        Text(
          label,
          style: GoogleFonts.urbanist(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildBottomBar(
    BookingProvider bookingProvider,
    SeatProvider seatProvider,
  ) {
    final selectedSeats = bookingProvider.selectedSeats;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xff1F222A),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selectedSeats.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Đã chọn: ${selectedSeats.map((s) => s.id).join(", ")}',
                    style: GoogleFonts.urbanist(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    '${bookingProvider.subtotal.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')} đ',
                    style: GoogleFonts.urbanist(
                      color: const Color(0xffE21221),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
            ],
            SizedBox(
              width: double.infinity,
              height: 48.h,
              child: ElevatedButton(
                onPressed:
                    selectedSeats.isEmpty
                        ? null
                        : () {
                          Navigator.pushNamed(context, '/booking/concessions');
                        },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xffE21221),
                  disabledBackgroundColor: Colors.grey.shade700,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Tiếp tục',
                  style: GoogleFonts.urbanist(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
