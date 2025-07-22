// Widget hiển thị một mục trailer trong danh sách
// Bao gồm hình thu nhỏ, tiêu đề, nguồn (YouTube) và xử lý sự kiện khi nhấn vào
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:movie_app/core/models/movie_details_model.dart';

class TrailerItemWidget extends StatelessWidget {
  final Video video;
  final Function(String) onTap;

  const TrailerItemWidget({
    super.key,
    required this.video,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // YouTube thumbnail URL format
    final thumbnailUrl = 'https://img.youtube.com/vi/${video.key}/0.jpg';

    return GestureDetector(
      onTap: () => onTap(video.key),
      child: Container(
        margin: const EdgeInsets.only(right: 16),
        width: 200,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Image.network(
                    thumbnailUrl,
                    height: 110,
                    width: 200,
                    fit: BoxFit.cover,
                    errorBuilder:
                        (context, error, stackTrace) => Container(
                          height: 110,
                          width: 200,
                          color: Colors.grey[800],
                          child: const Icon(
                            Icons.play_circle_outline,
                            color: Colors.white,
                            size: 40,
                          ),
                        ),
                  ),
                  Container(
                    height: 110,
                    width: 200,
                    color: Colors.black.withAlpha((0.3 * 255).toInt()),
                  ),
                  const Icon(
                    Icons.play_circle_fill,
                    color: Colors.white,
                    size: 40,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              video.name,
              style: GoogleFonts.urbanist(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
