import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:movie_app/routers/router_name.dart';

// Widget AppBar cho CategoryScreen
class CategoryAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String categoryType;

  const CategoryAppBar({super.key, required this.categoryType});

  String _getCategoryTitle(String type) {
    switch (type) {
      case 'now_playing':
        return 'Đang Chiếu';
      case 'top_rated':
        return 'Đánh Giá Cao';
      case 'upcoming':
        return 'Sắp Ra Mắt';
      case 'popular':
        return 'Phổ Biến';
      default:
        return 'Phim';
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xff181A20),
      elevation: 0,
      centerTitle: true,
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(26),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.arrow_back_ios,
            color: Colors.white,
            size: 18,
          ),
        ),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Text(
        _getCategoryTitle(categoryType),
        style: GoogleFonts.urbanist(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
      actions: [
        IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(26),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.search, color: Colors.white, size: 20),
          ),
          onPressed: () {
            Navigator.pushNamed(context, RouterName.search);
          },
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
