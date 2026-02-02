import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:movie_app/modules/booking/providers/booking_provider.dart';
import 'package:movie_app/modules/booking/widgets/countdown_timer.dart';

/// Màn hình xem lại đơn đặt vé trước khi thanh toán
class BookingReviewScreen extends StatelessWidget {
  const BookingReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff181A20),
      appBar: AppBar(
        backgroundColor: const Color(0xff181A20),
        title: Text(
          'Xác nhận đơn hàng',
          style: GoogleFonts.urbanist(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Consumer<BookingProvider>(
        builder: (context, bookingProvider, _) {
          return Column(
            children: [
              // Countdown timer
              Padding(
                padding: EdgeInsets.all(16.w),
                child: CountdownTimer(
                  remainingSeconds: bookingProvider.remainingSeconds,
                ),
              ),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildMovieInfo(bookingProvider),
                      SizedBox(height: 20.h),
                      _buildShowtimeInfo(bookingProvider),
                      SizedBox(height: 20.h),
                      _buildSeatsInfo(bookingProvider),
                      if (bookingProvider.selectedConcessions.isNotEmpty) ...[
                        SizedBox(height: 20.h),
                        _buildConcessionsInfo(bookingProvider),
                      ],
                      SizedBox(height: 20.h),
                      _buildPriceSummary(bookingProvider),
                    ],
                  ),
                ),
              ),

              // Bottom bar
              _buildBottomBar(context, bookingProvider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMovieInfo(BookingProvider bookingProvider) {
    return Row(
      children: [
        if (bookingProvider.moviePoster != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              bookingProvider.moviePoster!,
              width: 80.w,
              height: 120.h,
              fit: BoxFit.cover,
              errorBuilder:
                  (_, __, ___) => Container(
                    width: 80.w,
                    height: 120.h,
                    color: Colors.grey.shade800,
                  ),
            ),
          ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                bookingProvider.movieTitle ?? '',
                style: GoogleFonts.urbanist(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                bookingProvider.selectedShowtime?.format ?? '',
                style: GoogleFonts.urbanist(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildShowtimeInfo(BookingProvider bookingProvider) {
    final showtime = bookingProvider.selectedShowtime;
    if (showtime == null) return const SizedBox();

    return _buildSection(
      title: 'Thông tin suất chiếu',
      children: [
        _buildInfoRow('Rạp', bookingProvider.selectedCinema?.name ?? ''),
        _buildInfoRow('Phòng', bookingProvider.selectedScreen?.name ?? ''),
        _buildInfoRow(
          'Ngày',
          DateFormat('dd/MM/yyyy').format(showtime.startTime),
        ),
        _buildInfoRow('Giờ', DateFormat('HH:mm').format(showtime.startTime)),
      ],
    );
  }

  Widget _buildSeatsInfo(BookingProvider bookingProvider) {
    final seats = bookingProvider.selectedSeats;
    return _buildSection(
      title: 'Ghế đã chọn',
      children: [
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children:
              seats.map((seat) {
                return Chip(
                  label: Text(
                    seat.id,
                    style: GoogleFonts.urbanist(color: Colors.white),
                  ),
                  backgroundColor: const Color(0xffE21221),
                );
              }).toList(),
        ),
        SizedBox(height: 8.h),
        _buildInfoRow(
          'Tổng tiền vé',
          '${bookingProvider.subtotal.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')} đ',
          isPrice: true,
        ),
      ],
    );
  }

  Widget _buildConcessionsInfo(BookingProvider bookingProvider) {
    final concessions = bookingProvider.selectedConcessions;
    return _buildSection(
      title: 'Combo đã chọn',
      children: [
        ...concessions.map(
          (item) => Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '${item.quantity}x ${item.name}',
                    style: GoogleFonts.urbanist(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ),
                Text(
                  '${item.total.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')} đ',
                  style: GoogleFonts.urbanist(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
        const Divider(color: Colors.white24),
        _buildInfoRow(
          'Tổng tiền combo',
          '${bookingProvider.concessionTotal.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')} đ',
          isPrice: true,
        ),
      ],
    );
  }

  Widget _buildPriceSummary(BookingProvider bookingProvider) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xff1F222A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _buildInfoRow(
            'Tổng cộng',
            '${bookingProvider.totalAmount.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')} đ',
            isTotal: true,
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.urbanist(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 12.h),
        ...children,
      ],
    );
  }

  Widget _buildInfoRow(
    String label,
    String value, {
    bool isPrice = false,
    bool isTotal = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.urbanist(
              color: isTotal ? Colors.white : Colors.white70,
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.urbanist(
              color:
                  isPrice || isTotal ? const Color(0xffE21221) : Colors.white,
              fontSize: isTotal ? 20 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(
    BuildContext context,
    BookingProvider bookingProvider,
  ) {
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
        child: SizedBox(
          width: double.infinity,
          height: 48.h,
          child: ElevatedButton(
            onPressed:
                bookingProvider.isCreatingBooking
                    ? null
                    : () async {
                      // Check authentication before creating booking
                      if (!bookingProvider.isAuthenticated) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Bạn cần đăng nhập để hoàn tất đặt vé',
                              style: GoogleFonts.urbanist(),
                            ),
                            action: SnackBarAction(
                              label: 'Đăng nhập',
                              onPressed: () {
                                Navigator.pushNamed(context, '/login');
                              },
                            ),
                          ),
                        );
                        return;
                      }

                      final success = await bookingProvider.createBooking();
                      if (success && context.mounted) {
                        Navigator.pushNamed(context, '/booking/payment');
                      } else if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Không thể tạo đơn hàng'),
                          ),
                        );
                      }
                    },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xffE21221),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child:
                bookingProvider.isCreatingBooking
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                      'Thanh toán',
                      style: GoogleFonts.urbanist(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
          ),
        ),
      ),
    );
  }
}
