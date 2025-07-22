// Widget hiển thị danh sách các trailer của phim
// Xử lý hiển thị các trailer từ YouTube và xử lý sự kiện khi người dùng nhấn vào trailer
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:movie_app/core/models/movie_details_model.dart';
import 'package:movie_app/modules/details/widgets/trailer_item_widget.dart';

class TrailersSectionWidget extends StatelessWidget {
  final List<Video> videos;
  final Function(String) onVideoTap;

  const TrailersSectionWidget({
    super.key,
    required this.videos,
    required this.onVideoTap,
  });

  @override
  Widget build(BuildContext context) {
    if (videos.isEmpty) {
      return Center(
        child: Text(
          'No trailers available',
          style: GoogleFonts.urbanist(color: Colors.white70),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 16),
      itemCount: videos.length,
      itemBuilder: (context, index) {
        final video = videos[index];
        return TrailerItemWidget(video: video, onTap: onVideoTap);
      },
    );
  }
}
