// Widget hiển thị màn hình lỗi khi không thể tải thông tin phim
// Hiển thị thông báo lỗi và các nút thử lại, quay lại
import 'package:flutter/material.dart';
import 'package:movie_app/core/widgets/button_text_widget.dart';

// Màn hình hiển thị khi có lỗi trong quá trình tải dữ liệu phim
class MovieDetailsErrorScreen extends StatelessWidget {
  final String errorMessage;
  final VoidCallback onRetry;
  final VoidCallback onBack;

  const MovieDetailsErrorScreen({
    super.key,
    required this.errorMessage,
    required this.onRetry,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff181A20),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Lỗi: $errorMessage',
              style: const TextStyle(color: Colors.white),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ButtonTextWidget(
              text: 'Thử lại',
              color: Colors.redAccent,
              radius: 30,
              onTap: onRetry,
            ),
            const SizedBox(height: 8),
            ButtonTextWidget(
              text: 'Quay lại',
              color: Colors.grey,
              radius: 30,
              onTap: onBack,
            ),
          ],
        ),
      ),
    );
  }
}
