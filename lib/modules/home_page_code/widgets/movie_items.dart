import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Widget hiển thị một item phim trong danh sách
// Bao gồm poster, đánh giá và xử lý sự kiện khi nhấn vào phim
class MovieItem extends StatelessWidget {
  final String imagePath;
  final String rating;
  final int movieId;
  final VoidCallback? onTap;

  const MovieItem({
    super.key,
    required this.imagePath,
    required this.rating,
    required this.movieId,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              imagePath,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey[900],
                  child: const Center(
                    child: Icon(Icons.broken_image, color: Colors.white70),
                  ),
                );
              },
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  color: Colors.grey[900],
                  child: const Center(
                    child: CircularProgressIndicator(color: Colors.redAccent),
                  ),
                );
              },
            ),
            Positioned(
              top: 8,
              left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE21221),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  rating,
                  style: GoogleFonts.urbanist(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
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
