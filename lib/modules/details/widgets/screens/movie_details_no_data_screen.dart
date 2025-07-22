// Widget hiển thị màn hình khi không có dữ liệu phim
// Hiển thị thông báo không có dữ liệu
import 'package:flutter/material.dart';

// Màn hình hiển thị khi không có dữ liệu phim
class MovieDetailsNoDataScreen extends StatelessWidget {
  const MovieDetailsNoDataScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xff181A20),
      body: Center(
        child: Text(
          'Không có dữ liệu phim',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}
