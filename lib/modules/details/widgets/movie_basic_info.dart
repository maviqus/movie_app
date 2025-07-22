// Widget hiển thị thông tin cơ bản của phim
// Bao gồm tiêu đề, đánh giá, năm phát hành, thể loại và mô tả
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movie_app/core/models/movie_details_model.dart';
import 'package:movie_app/core/widgets/button_text_widget.dart';
import 'package:provider/provider.dart';
import 'package:movie_app/modules/details/providers/movie_details_provider.dart';

class MovieBasicInfo extends StatelessWidget {
  final MovieDetailsModel movie;
  const MovieBasicInfo({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          movie.title,
          style: GoogleFonts.urbanist(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        SizedBox(height: 8.h),
        Row(
          children: [
            const Icon(Icons.star, color: Colors.amber, size: 16),
            SizedBox(width: 4.w),
            Text(
              '${movie.voteAverage.toStringAsFixed(1)} (TMDb)',
              style: GoogleFonts.urbanist(color: Colors.white70, fontSize: 14),
            ),
            SizedBox(width: 16.w),
            const Icon(Icons.calendar_today, color: Colors.white70, size: 14),
            SizedBox(width: 4.w),
            Text(
              movie.releaseDate.isNotEmpty
                  ? DateTime.parse(movie.releaseDate).year.toString()
                  : 'N/A',
              style: GoogleFonts.urbanist(color: Colors.white70, fontSize: 14),
            ),
            SizedBox(width: 16.w),
            if (movie.runtime > 0) ...[
              const Icon(Icons.timer_outlined, color: Colors.white70, size: 14),
              SizedBox(width: 4.w),
              Text(
                '${movie.runtime} minutes',
                style: GoogleFonts.urbanist(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ],
          ],
        ),
        SizedBox(height: 8.h),
        Text(
          'Genre: ${movie.genres.map((g) => g.name).join(", ")}',
          style: GoogleFonts.urbanist(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.white70,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          movie.overview,
          style: GoogleFonts.urbanist(
            fontSize: 14,
            height: 1.4,
            color: const Color.fromARGB(180, 255, 255, 255),
          ),
        ),
        SizedBox(height: 20),
        _MovieActionButtons(),
      ],
    );
  }
}

class _MovieActionButtons extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MovieDetailsProvider>();
    return Row(
      children: [
        Expanded(
          child: ButtonTextWidget(
            text: 'Play',
            color: const Color(0xffE21221),
            radius: 30,
            onTap: () {
              if (provider.hasVideos) {
                provider.launchYoutubeVideo(provider.videos.first.key);
              }
            },
            textStyle: GoogleFonts.urbanist(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            height: 48,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ButtonTextWidget(
            text: 'Download',
            color: Colors.transparent,
            radius: 30,
            onTap: () {},
            textStyle: GoogleFonts.urbanist(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            height: 48,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ButtonTextWidget(
            height: 48,
            text: 'My List',
            color: Colors.transparent,
            borderColor: Colors.white,
            borderWidth: 1,
            radius: 30,
            onTap: () {},
            textStyle: GoogleFonts.urbanist(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ],
    );
  }
}
