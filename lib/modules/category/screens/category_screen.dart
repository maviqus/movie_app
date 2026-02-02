import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:movie_app/core/utils/responsize_utils.dart';
import 'package:movie_app/core/widgets/load_more_widget.dart';
import 'package:movie_app/modules/category/providers/category_provider.dart';
import 'package:movie_app/modules/category/widgets/category_app_bar.dart';
import 'package:movie_app/modules/home_page_code/widgets/movie_items.dart';
import 'package:movie_app/routers/router_name.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  final RefreshController _refreshController = RefreshController(
    initialRefresh: false,
  );
  String _categoryType = 'popular';
  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is String) _categoryType = args;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<CategoryProvider>().refreshMovies(
            movieType: _categoryType,
          );
        }
      });
      _isInitialized = true;
    }
  }

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    await context.read<CategoryProvider>().refreshMovies(
      movieType: _categoryType,
    );
    _refreshController.refreshCompleted();
  }

  Future<void> _onLoading() async {
    final provider = context.read<CategoryProvider>();
    await provider.loadMoreMovies();
    if (provider.hasReachedEnd) {
      _refreshController.loadNoData();
    } else {
      _refreshController.loadComplete();
    }
  }

  Widget _buildInitialLoading() {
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

  Widget _buildErrorState(CategoryProvider provider) {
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
            const Icon(Icons.error_outline, color: Colors.redAccent, size: 48),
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
              provider.errorMessage ?? 'Đã xảy ra lỗi không xác định',
              style: GoogleFonts.urbanist(color: Colors.white70, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => provider.refreshMovies(movieType: _categoryType),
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

  Widget _buildEmptyState() {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff181A20),
      appBar: CategoryAppBar(categoryType: _categoryType),
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(top: 70), // Space for nav bar
              child: Consumer<CategoryProvider>(
                builder: (context, provider, _) {
                  if (provider.isLoading && provider.newMovies.isEmpty) {
                    return _buildInitialLoading();
                  }

                  if (provider.hasError && provider.newMovies.isEmpty) {
                    return _buildErrorState(provider);
                  }

                  if (provider.newMovies.isEmpty && !provider.isLoading) {
                    return _buildEmptyState();
                  }

                  return SmartRefresher(
                    enablePullDown: true,
                    enablePullUp: !provider.hasReachedEnd,
                    header: WaterDropHeader(
                      waterDropColor: Colors.redAccent,
                      complete: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.check,
                            color: Colors.green,
                            size: 16,
                          ),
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
                    controller: _refreshController,
                    onRefresh: _onRefresh,
                    onLoading: _onLoading,
                    child: GridView.builder(
                      padding: const EdgeInsets.all(20),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: isMobile(context) ? 2 : 4,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        childAspectRatio: 0.7,
                      ),
                      itemCount: provider.newMovies.length,
                      itemBuilder: (context, index) {
                        final movie = provider.newMovies[index];
                        final rating =
                            movie.voteAverage > 0
                                ? movie.voteAverage.toStringAsFixed(1)
                                : 'N/A';

                        return MovieItem(
                          imagePath:
                              'https://image.tmdb.org/t/p/w500${movie.posterPath}',
                          rating: rating,
                          movieId: movie.id,
                          onTap:
                              () => Navigator.pushNamed(
                                context,
                                RouterName.movieDetails,
                                arguments: movie.id,
                              ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ),
          // Top navigation bar
          _TopNavigationBar(),
        ],
      ),
    );
  }
}

// Navigation bar component (same as home screen)
class _TopNavigationBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xff0D0D0D).withOpacity(0.95),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Logo
          SizedBox(
            width: 40,
            height: 40,
            child: Image.asset(
              'assets/images/Type=Logo Default, Component=Logo.png',
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 48),
          // Menu items
          _TopMenuItem(
            label: 'Home',
            isActive: false,
            onTap: () => Navigator.pop(context),
          ),
          const SizedBox(width: 32),
          _TopMenuItem(label: 'Movies', isActive: true, onTap: () {}),
          const SizedBox(width: 32),
          _TopMenuItem(
            label: 'Lịch sử',
            isActive: false,
            onTap: () {
              Navigator.pushNamed(context, RouterName.bookingHistory);
            },
          ),
          const Spacer(),
          // Right side: Search + Sign In / User Name
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white, size: 24),
            onPressed: () => Navigator.pushNamed(context, RouterName.search),
          ),
          const SizedBox(width: 16),
          // Auth-aware button
          StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, snapshot) {
              final user = snapshot.data;

              if (user != null) {
                // User is logged in - show user name with dropdown
                return PopupMenuButton<String>(
                  offset: const Offset(0, 50),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xffE21221),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.person, color: Colors.white, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          user.displayName ??
                              user.email?.split('@')[0] ??
                              'User',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_drop_down,
                          color: Colors.white,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                  itemBuilder:
                      (context) => [
                        PopupMenuItem(
                          value: 'signout',
                          child: Row(
                            children: [
                              const Icon(
                                Icons.logout,
                                color: Colors.red,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Sign Out',
                                style: TextStyle(color: Colors.grey[800]),
                              ),
                            ],
                          ),
                        ),
                      ],
                  onSelected: (value) async {
                    if (value == 'signout') {
                      await FirebaseAuth.instance.signOut();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Đã đăng xuất'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    }
                  },
                );
              } else {
                // User is not logged in - show Sign In button
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xffE21221),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, RouterName.login);
                    },
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'Sign In',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

// Menu item widget
class _TopMenuItem extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback? onTap;

  const _TopMenuItem({required this.label, this.isActive = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          decoration: BoxDecoration(
            border:
                isActive
                    ? const Border(
                      bottom: BorderSide(color: Color(0xffE21221), width: 3),
                    )
                    : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }
}
