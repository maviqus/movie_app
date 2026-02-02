import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:movie_app/modules/booking/providers/booking_provider.dart';
import 'package:movie_app/modules/booking/models/concession_model.dart';
import 'package:movie_app/modules/booking/data/mock_concession_data.dart';
import 'package:movie_app/modules/booking/widgets/concession_card.dart';

/// Màn hình chọn combo bắp nước
class ConcessionScreen extends StatefulWidget {
  const ConcessionScreen({super.key});

  @override
  State<ConcessionScreen> createState() => _ConcessionScreenState();
}

class _ConcessionScreenState extends State<ConcessionScreen> {
  List<Concession> _concessions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadConcessions();
  }

  Future<void> _loadConcessions() async {
    setState(() => _isLoading = true);
    // Simulate loading with mock data
    await Future.delayed(const Duration(milliseconds: 300));
    setState(() {
      _concessions = MockConcessionData.getAvailableConcessions();
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff181A20),
      appBar: AppBar(
        backgroundColor: const Color(0xff181A20),
        title: Text(
          'Chọn combo',
          style: GoogleFonts.urbanist(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pushNamed(context, '/booking/review');
            },
            child: Text(
              'Bỏ qua',
              style: GoogleFonts.urbanist(color: Colors.white70, fontSize: 14),
            ),
          ),
        ],
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Consumer<BookingProvider>(
                builder: (context, bookingProvider, _) {
                  return Column(
                    children: [
                      Expanded(
                        child:
                            _concessions.isEmpty
                                ? Center(
                                  child: Text(
                                    'Không có combo nào',
                                    style: GoogleFonts.urbanist(
                                      color: Colors.white70,
                                      fontSize: 16,
                                    ),
                                  ),
                                )
                                : ListView.builder(
                                  padding: EdgeInsets.all(16.w),
                                  itemCount: _concessions.length,
                                  itemBuilder: (context, index) {
                                    final concession = _concessions[index];
                                    final quantity = bookingProvider
                                        .getConcessionQuantity(concession.id);

                                    return ConcessionCard(
                                      concession: concession,
                                      quantity: quantity,
                                      onQuantityChanged: (newQuantity) {
                                        bookingProvider.updateConcession(
                                          concession,
                                          newQuantity,
                                        );
                                      },
                                    );
                                  },
                                ),
                      ),
                      _buildBottomBar(bookingProvider),
                    ],
                  );
                },
              ),
    );
  }

  Widget _buildBottomBar(BookingProvider bookingProvider) {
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
            if (bookingProvider.selectedConcessions.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Tổng combo:',
                    style: GoogleFonts.urbanist(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    '${bookingProvider.concessionTotal.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')} đ',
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
                onPressed: () {
                  Navigator.pushNamed(context, '/booking/review');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xffE21221),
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
