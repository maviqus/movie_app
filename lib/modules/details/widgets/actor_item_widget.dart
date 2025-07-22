// Widget hiển thị thông tin của một diễn viên trong phần cast
// Bao gồm ảnh đại diện và tên của diễn viên
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:movie_app/core/models/movie_details_model.dart';

class ActorItemWidget extends StatelessWidget {
  final Cast actor;
  final double size;

  const ActorItemWidget({super.key, required this.actor, this.size = 36});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 16),
      width: size * 2.2,
      child: Column(
        children: [
          CircleAvatar(
            radius: size,
            backgroundImage: NetworkImage(
              actor.profilePath.isNotEmpty
                  ? 'https://image.tmdb.org/t/p/w200${actor.profilePath}'
                  : 'https://via.placeholder.com/200x300',
            ),
            backgroundColor: Colors.grey[800],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Text(
              actor.name,
              style: GoogleFonts.urbanist(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
