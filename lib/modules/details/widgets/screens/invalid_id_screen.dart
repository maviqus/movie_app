// Widget hiển thị màn hình lỗi khi ID phim không hợp lệ
// Hiển thị thông báo lỗi và nút quay lại
import 'package:flutter/material.dart';
import 'package:movie_app/core/widgets/button_text_widget.dart';

// Màn hình hiển thị khi ID phim không hợp lệ
class InvalidIdScreen extends StatelessWidget {
  final VoidCallback onBack;

  const InvalidIdScreen({super.key, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff181A20),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'ID phim không hợp lệ',
              style: TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 16),
            ButtonTextWidget(
              text: 'Quay lại',
              color: Colors.redAccent,
              radius: 30,
              onTap: onBack,
            ),
          ],
        ),
      ),
    );
  }
}
