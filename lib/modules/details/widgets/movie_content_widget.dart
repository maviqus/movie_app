// Widget hiển thị nội dung chính của màn hình chi tiết phim
// Kết hợp tất cả các phần: app bar, thông tin cơ bản, diễn viên và các tab
import 'package:flutter/material.dart';
import 'package:movie_app/core/models/movie_details_model.dart';
import 'package:movie_app/modules/details/providers/movie_details_provider.dart';
import 'package:movie_app/modules/details/widgets/cast_section_widget.dart';
import 'package:movie_app/modules/details/widgets/loading/movie_detail_cast_loading.dart';
import 'package:movie_app/modules/details/widgets/movie_basic_info.dart';
import 'package:movie_app/modules/details/widgets/movie_detail_app_bar.dart';
import 'package:movie_app/modules/details/widgets/tabs_section.dart';

// Widget hiển thị nội dung chính của chi tiết phim
// Bao gồm app bar, thông tin cơ bản, diễn viên và các tab
class MovieContentWidget extends StatelessWidget {
  final MovieDetailsModel movie;
  final MovieDetailsProvider provider;
  final TabController tabController;
  final Animation<double> fadeAnimation;

  const MovieContentWidget({
    super.key,
    required this.movie,
    required this.provider,
    required this.tabController,
    required this.fadeAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff181A20),
      body: FadeTransition(
        opacity: fadeAnimation,
        child: CustomScrollView(
          slivers: [
            // App bar với hình nền
            MovieDetailAppBar(movie: movie),

            // Nội dung chi tiết
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Thông tin cơ bản của phim
                    MovieBasicInfo(movie: movie),

                    const SizedBox(height: 24),

                    // Phần diễn viên
                    _buildCastSection(),

                    const SizedBox(height: 24),

                    // Các tab: Trailers, More Like This, Comments
                    TabsSection(tabController: tabController),

                    const SizedBox(height: 50),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Phần hiển thị diễn viên
  Widget _buildCastSection() {
    if (provider.hasCast) {
      return CastSectionWidget(cast: provider.cast);
    } else if (provider.isLoadingAdditionalData) {
      return const MovieDetailCastLoading();
    } else {
      return const Center(
        child: Text(
          'Không có thông tin diễn viên',
          style: TextStyle(color: Colors.white70),
        ),
      );
    }
  }
}
