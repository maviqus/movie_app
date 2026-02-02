import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:movie_app/modules/booking/providers/booking_provider.dart';
import 'package:movie_app/modules/booking/services/vietqr_payment_service.dart';
import 'package:movie_app/modules/booking/widgets/countdown_timer.dart';

/// Màn hình thanh toán với QR code chuyển khoản ngân hàng
class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final VietQRPaymentService _paymentService = VietQRPaymentService();
  String? _qrData;
  Map<String, String>? _bankInfo;
  bool _isLoadingQR = true;

  @override
  void initState() {
    super.initState();
    _generateQRCode();
  }

  Future<void> _generateQRCode() async {
    final bookingProvider = context.read<BookingProvider>();
    final bookingId = bookingProvider.currentBookingId;

    if (bookingId == null) {
      setState(() => _isLoadingQR = false);
      return;
    }

    // Sử dụng VietQR API để tạo QR code chuẩn
    final qrImageUrl = _paymentService.getVietQRImageUrl(
      amount: bookingProvider.totalAmount,
      content: bookingId,
    );

    setState(() {
      _qrData = qrImageUrl; // URL của ảnh QR từ VietQR API
      _bankInfo = _paymentService.getBankInfo();
      _isLoadingQR = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff181A20),
      appBar: AppBar(
        backgroundColor: const Color(0xff181A20),
        title: Text(
          'Thanh toán',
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
              // Timer
              Padding(
                padding: EdgeInsets.all(16.w),
                child: CountdownTimer(
                  remainingSeconds: bookingProvider.remainingSeconds,
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    children: [
                      // Instructions
                      Text(
                        'Quét mã QR để thanh toán',
                        style: GoogleFonts.urbanist(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'Sử dụng app ngân hàng để quét mã QR bên dưới',
                        style: GoogleFonts.urbanist(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 24.h),

                      // QR Code từ VietQR API
                      Container(
                        padding: EdgeInsets.all(20.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child:
                            _isLoadingQR
                                ? const SizedBox(
                                  width: 250,
                                  height: 250,
                                  child: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                )
                                : _qrData != null
                                ? Image.network(
                                  _qrData!,
                                  width: 250,
                                  height: 250,
                                  fit: BoxFit.contain,
                                  loadingBuilder: (
                                    context,
                                    child,
                                    loadingProgress,
                                  ) {
                                    if (loadingProgress == null) return child;
                                    return const SizedBox(
                                      width: 250,
                                      height: 250,
                                      child: Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    );
                                  },
                                  errorBuilder: (context, error, stackTrace) {
                                    return SizedBox(
                                      width: 250,
                                      height: 250,
                                      child: Center(
                                        child: Text(
                                          'Không thể tải QR code',
                                          style: GoogleFonts.urbanist(),
                                        ),
                                      ),
                                    );
                                  },
                                )
                                : SizedBox(
                                  width: 250,
                                  height: 250,
                                  child: Center(
                                    child: Text(
                                      'Không thể tạo mã QR',
                                      style: GoogleFonts.urbanist(),
                                    ),
                                  ),
                                ),
                      ),

                      SizedBox(height: 16.h),

                      // Bank Information
                      if (_bankInfo != null)
                        Container(
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: const Color(0xff1F222A),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Thông tin chuyển khoản',
                                style: GoogleFonts.urbanist(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 12.h),
                              _bankInfoRow(
                                'Ngân hàng',
                                _bankInfo!['bankName']!,
                              ),
                              _bankInfoRow(
                                'Số tài khoản',
                                _bankInfo!['accountNumber']!,
                              ),
                              _bankInfoRow(
                                'Tên tài khoản',
                                _bankInfo!['accountName']!,
                              ),
                            ],
                          ),
                        ),

                      SizedBox(height: 16.h),

                      // Amount
                      Container(
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: const Color(0xff1F222A),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Số tiền:',
                              style: GoogleFonts.urbanist(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              '${bookingProvider.totalAmount.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')} đ',
                              style: GoogleFonts.urbanist(
                                color: const Color(0xffE21221),
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 16.h),

                      // Instructions list
                      _buildInstructions(),
                    ],
                  ),
                ),
              ),

              // Confirmation button
              Container(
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
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        // Xác nhận đã chuyển khoản
                        try {
                          await bookingProvider.confirmPayment(
                            'MANUAL_${DateTime.now().millisecondsSinceEpoch}',
                            qrCode: _qrData,
                          );

                          if (!mounted) return;

                          // Use Navigator.of to avoid disposed view
                          Navigator.of(
                            context,
                            rootNavigator: true,
                          ).pushNamedAndRemoveUntil(
                            '/booking/confirmation',
                            (route) => route.isFirst,
                          );
                        } catch (e) {
                          if (!mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Lỗi xác nhận thanh toán: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.check_circle, color: Colors.white),
                      label: Text(
                        'Tôi đã chuyển khoản',
                        style: GoogleFonts.urbanist(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xffE21221),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _bankInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.urbanist(color: Colors.white70, fontSize: 14),
          ),
          Row(
            children: [
              Text(
                value,
                style: GoogleFonts.urbanist(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(width: 8.w),
              GestureDetector(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: value));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Đã sao chép: $value'),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
                child: const Icon(Icons.copy, size: 16, color: Colors.white54),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInstructions() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xff1F222A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hướng dẫn:',
            style: GoogleFonts.urbanist(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 12.h),
          _instructionItem('1', 'Mở app ngân hàng của bạn'),
          _instructionItem('2', 'Chọn chức năng quét mã QR'),
          _instructionItem('3', 'Quét mã QR phía trên'),
          _instructionItem('4', 'Xác nhận thanh toán'),
          _instructionItem('5', 'Nhấn "Tôi đã chuyển khoản" sau khi hoàn tất'),
        ],
      ),
    );
  }

  Widget _instructionItem(String number, String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24.w,
            height: 24.w,
            decoration: const BoxDecoration(
              color: Color(0xffE21221),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: GoogleFonts.urbanist(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.urbanist(color: Colors.white70, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
