import 'package:flutter/material.dart';
import 'package:movie_app/data/providers/movie_provider.dart';
import 'package:movie_app/modules/details/providers/movie_details_provider.dart';
import 'package:movie_app/modules/details/widgets/movie_content_widget.dart';
import 'package:movie_app/modules/details/widgets/screens/invalid_id_screen.dart';
import 'package:movie_app/modules/details/widgets/screens/movie_details_error_screen.dart';
import 'package:movie_app/modules/details/widgets/screens/movie_details_loading_screen.dart';
import 'package:movie_app/modules/details/widgets/screens/movie_details_no_data_screen.dart';
import 'package:provider/provider.dart';

class MovieDetailsScreen extends StatelessWidget {
  final int movieId;
  const MovieDetailsScreen({super.key, required this.movieId});

  @override
  Widget build(BuildContext context) {
    // Kiểm tra ID phim có hợp lệ không
    if (movieId <= 0) {
      return InvalidIdScreen(onBack: () => Navigator.of(context).pop());
    }

    // Khởi tạo provider quản lý dữ liệu phim
    return ChangeNotifierProvider(
      create: (_) => MovieDetailsProvider(context.read<MovieProvider>()),
      child: _MovieDetailsContent(movieId: movieId),
    );
  }
}

// Widget con xử lý nội dung và trạng thái của màn hình chi tiết phim
// Quản lý các trạng thái loading, error và hiển thị nội dung
class _MovieDetailsContent extends StatefulWidget {
  final int movieId;

  const _MovieDetailsContent({required this.movieId});

  @override
  State<_MovieDetailsContent> createState() => _MovieDetailsContentState();
}

class _MovieDetailsContentState extends State<_MovieDetailsContent>
    with TickerProviderStateMixin {
  late TabController
  _tabController; // Điều khiển các tab (Trailers, More Like This, Comments)
  late AnimationController
  _fadeController; // Điều khiển hiệu ứng fade in khi load xong
  late Animation<double> _fadeAnimation; // Animation cho hiệu ứng fade in
  bool _isInitialized = false; // Đánh dấu đã khởi tạo dữ liệu cơ bản chưa

  @override
  void initState() {
    super.initState();
    // Khởi tạo controllers cho tab và animation
    _tabController = TabController(length: 3, vsync: this);
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );

    // Tải dữ liệu phim khi khởi tạo màn hình
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _fadeController.forward();
        context
            .read<MovieDetailsProvider>()
            .loadBasicMovieDetails(widget.movieId)
            .then((_) {
              if (mounted) {
                setState(() => _isInitialized = true);
                // Tải thêm dữ liệu bổ sung (diễn viên, video) sau khi đã load thông tin cơ bản
                context.read<MovieDetailsProvider>().loadFullMovieDetails(
                  widget.movieId,
                );
              }
            });
      }
    });
  }

  @override
  void dispose() {
    // Giải phóng tài nguyên khi widget bị hủy
    _tabController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MovieDetailsProvider>(
      builder: (context, provider, _) {
        // Hiển thị màn hình loading khi đang tải dữ liệu
        if (provider.isLoading && !_isInitialized) {
          return const MovieDetailsLoadingScreen();
        }

        // Hiển thị màn hình lỗi khi có lỗi xảy ra
        if (provider.errorMessage != null && !_isInitialized) {
          return MovieDetailsErrorScreen(
            errorMessage: provider.errorMessage!,
            onRetry: () {
              // Tải lại dữ liệu khi người dùng nhấn nút thử lại
              context
                  .read<MovieDetailsProvider>()
                  .loadBasicMovieDetails(widget.movieId)
                  .then((_) {
                    if (mounted) {
                      setState(() => _isInitialized = true);
                      context.read<MovieDetailsProvider>().loadFullMovieDetails(
                        widget.movieId,
                      );
                    }
                  });
            },
            onBack: () => Navigator.of(context).pop(),
          );
        }

        // Hiển thị màn hình không có dữ liệu nếu không tìm thấy thông tin phim
        if (provider.movieDetails == null) {
          return const MovieDetailsNoDataScreen();
        }

        // Hiển thị nội dung chính của phim khi đã tải xong dữ liệu
        return MovieContentWidget(
          movie: provider.movieDetails!,
          provider: provider,
          tabController: _tabController,
          fadeAnimation: _fadeAnimation,
        );
      },
    );
  }
}
