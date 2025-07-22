// Widget hiển thị phần thông tin diễn viên của phim
// Bao gồm tiêu đề và danh sách các diễn viên có thể cuộn ngang
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:movie_app/core/models/movie_details_model.dart';
import 'package:movie_app/modules/details/widgets/actor_item_widget.dart';

class CastSectionWidget extends StatelessWidget {
  final List<Cast> cast;

  const CastSectionWidget({super.key, required this.cast});

  @override
  Widget build(BuildContext context) {
    if (cast.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Text(
          'Cast',
          style: GoogleFonts.urbanist(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 140,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: cast.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: EdgeInsets.only(right: 12),
                child: ActorItemWidget(actor: cast[index]),
              );
            },
          ),
        ),
      ],
    );
  }
}
