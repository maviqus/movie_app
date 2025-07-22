// Widget hiển thị trạng thái đang tải cho phần trailer
// Sử dụng Shimmer để tạo hiệu ứng loading cho danh sách trailer
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class MovieDetailTrailersLoading extends StatelessWidget {
  const MovieDetailTrailersLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 16),
      itemCount: 3,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[800]!,
          highlightColor: Colors.grey[600]!,
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.grey[900],
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              leading: Container(
                width: 80,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              title: Container(height: 16, width: 120, color: Colors.white),
              subtitle: Container(
                height: 12,
                width: 60,
                color: Colors.white,
                margin: const EdgeInsets.only(top: 8),
              ),
              trailing: Container(width: 16, height: 16, color: Colors.white),
            ),
          ),
        );
      },
    );
  }
}
