// Widget hiển thị màn hình loading khi đang tải thông tin phim
// Hiển thị hiệu ứng loading kiểu hexagon dots
import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

// Màn hình hiển thị khi đang tải dữ liệu phim
class MovieDetailsLoadingScreen extends StatelessWidget {
  const MovieDetailsLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff181A20),
      body: Center(
        child: LoadingAnimationWidget.hexagonDots(
          color: Colors.redAccent,
          size: 50,
        ),
      ),
    );
  }
}
