import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:movie_app/core/models/movie_model.dart';
import 'package:movie_app/core/widgets/load_more_widget.dart';
import 'package:movie_app/modules/category/providers/category_provider.dart';
import 'package:movie_app/modules/home_page_code/widgets/movie_items.dart';
import 'package:movie_app/routers/router_name.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

// Widget chính hiển thị nội dung category
class CategoryContent extends StatelessWidget {
  final RefreshController refreshController;
  final VoidCallback onRefresh;
  final VoidCallback onLoading;

  const CategoryContent({
    super.key,
    required this.refreshController,
    required this.onRefresh,
    required this.onLoading,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<CategoryProvider>(
      builder: (context, provider, _) {
        // Hiển thị loading ban đầu
        if (provider.isLoading && provider.newMovies.isEmpty) {
          return const _CategoryInitialLoading();
        }

        // Hiển thị lỗi nếu không có dữ liệu
        if (provider.hasError && provider.newMovies.isEmpty) {
          return _CategoryErrorState(
            errorMessage: provider.errorMessage,
            onRetry: () => provider.refreshMovies(),
          );
        }

        // Hiển thị empty state
        if (provider.newMovies.isEmpty && !provider.isLoading) {
          return const _CategoryEmptyState();
        }

        // Hiển thị danh sách phim với SmartRefresher
        return SmartRefresher(
          enablePullDown: true,
          enablePullUp: !provider.hasReachedEnd,
          header: WaterDropHeader(
            waterDropColor: Colors.redAccent,
            complete: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check, color: Colors.green, size: 16),
                const SizedBox(width: 8),
                Text(
                  'Làm mới thành công',
                  style: GoogleFonts.urbanist(
                    color: Colors.green,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          footer: LoadMoreWidget.buildCustomFooter(),
          controller: refreshController,
          onRefresh: onRefresh,
          onLoading: onLoading,
          child: _CategoryMovieGrid(movies: provider.newMovies),
        );
      },
    );
  }
}

// Widget lắng nghe stream và build UI theo trạng thái
// ĐÃ BỊ XÓA VÀ GỘP LOGIC VÀO BUILDER CỦA CONSUMER

// Widget loading ban đầu
class _CategoryInitialLoading extends StatelessWidget {
  const _CategoryInitialLoading();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          LoadingAnimationWidget.hexagonDots(color: Colors.redAccent, size: 60),
          const SizedBox(height: 16),
          Text(
            'Đang tải phim...',
            style: GoogleFonts.urbanist(color: Colors.white70, fontSize: 16),
          ),
        ],
      ),
    );
  }
}

// Widget lỗi
class _CategoryErrorState extends StatelessWidget {
  final String? errorMessage;
  final VoidCallback onRetry;

  const _CategoryErrorState({this.errorMessage, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.red.withAlpha(26),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.red.withAlpha(77)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: Colors.redAccent, size: 48),
            const SizedBox(height: 16),
            Text(
              'Không thể tải danh sách phim',
              style: GoogleFonts.urbanist(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage ?? 'Đã xảy ra lỗi không xác định',
              style: GoogleFonts.urbanist(color: Colors.white70, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(
                'Thử lại',
                style: GoogleFonts.urbanist(fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Widget empty state
class _CategoryEmptyState extends StatelessWidget {
  const _CategoryEmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.movie_outlined, size: 80, color: Colors.grey[600]),
          const SizedBox(height: 16),
          Text(
            'Không tìm thấy phim nào',
            style: GoogleFonts.urbanist(
              color: Colors.white70,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Thử làm mới để tải lại dữ liệu',
            style: GoogleFonts.urbanist(color: Colors.white54, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

// Widget grid phim + trạng thái load more
class _CategoryMovieGrid extends StatelessWidget {
  final List<MovieModel> movies;

  const _CategoryMovieGrid({required this.movies});

  void _navigateToMovieDetails(BuildContext context, int movieId) {
    Navigator.pushNamed(context, RouterName.movieDetails, arguments: movieId);
  }

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.7,
      ),
      itemCount: movies.length,
      itemBuilder: (context, index) {
        final movie = movies[index];
        final rating =
            movie.voteAverage > 0
                ? movie.voteAverage.toStringAsFixed(1)
                : 'N/A';

        return MovieItem(
          imagePath: 'https://image.tmdb.org/t/p/w500${movie.posterPath}',
          rating: rating,
          movieId: movie.id,
          onTap: () => _navigateToMovieDetails(context, movie.id),
        );
      },
    );
  }
}
