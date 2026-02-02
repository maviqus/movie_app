import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movie_app/core/utils/responsize_utils.dart';
import 'package:movie_app/data/providers/movie_provider.dart';
import 'package:movie_app/core/models/movie_model.dart';
import 'package:movie_app/modules/home_page_code/widgets/movie_items.dart';
import 'package:movie_app/modules/home_page_code/widgets/movie_scroll_widget.dart';
import 'package:movie_app/modules/home_page_code/widgets/banner_carousel.dart';
import 'package:movie_app/routers/router_name.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Màn hình trang chủ của ứng dụng
// Hiển thị banner chính và các danh sách phim phổ biến, đang chiếu, top đánh giá và sắp ra mắt
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
  }

  void _navigateToMovieDetails(BuildContext context, int movieId) {
    // // Check if we're already on this movie's details page
    // final currentRoute = ModalRoute.of(context);
    // if (currentRoute?.settings.name == RouterName.movieDetails &&
    //     currentRoute?.settings.arguments == movieId) {
    //   return;
    // }

    // // Schedule navigation for after frame completes
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   if (context.mounted) {
    //     Navigator.pushNamed(
    //       context,
    //       RouterName.movieDetails,
    //       arguments: movieId,
    //     );
    //   }
    // });
    Navigator.pushNamed(context, RouterName.movieDetails, arguments: movieId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff181A20),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                // Auto-carousel banner with first 10 movies
                FutureBuilder<List<MovieModel>>(
                  future: context.read<MovieProvider>().getDiscoverMovies(),
                  builder: (context, snapshot) {
                    if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                      final movies = snapshot.data!.take(10).toList();

                      return BannerCarousel(movies: movies);
                    }
                    // Fallback loading state
                    return Container(
                      width: double.infinity,
                      height: 500.h,
                      decoration: const BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage('assets/images/Image.png'),
                          fit: BoxFit.cover,
                        ),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withOpacity(0.3),
                              const Color(0xff181A20),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                SizedBox(height: 24.h),
                SizedBox(
                  height: 250,
                  child: FutureBuilder(
                    future: context.read<MovieProvider>().getPopularMovie(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return AnimatedOpacity(
                          opacity: 1,
                          duration: const Duration(milliseconds: 400),
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        );
                      } else if (snapshot.hasError) {
                        return Center(child: Text('Error: ${snapshot.error}'));
                      } else if (snapshot.hasData) {
                        final movies = snapshot.data!;
                        return MovieScrollWidget(
                          title: 'Top 10 Popular',
                          onSeeAll: () {
                            Navigator.pushNamed(
                              context,
                              RouterName.category,
                              arguments: 'popular',
                            );
                          },
                          movieItems:
                              movies
                                  .take(10)
                                  .map(
                                    (movie) => MovieItem(
                                      imagePath:
                                          'https://image.tmdb.org/t/p/w500${movie.posterPath}',
                                      rating: movie.voteAverage.toStringAsFixed(
                                        1,
                                      ),
                                      movieId: movie.id,
                                      onTap:
                                          () => _navigateToMovieDetails(
                                            context,
                                            movie.id,
                                          ),
                                    ),
                                  )
                                  .toList(),
                        );
                      } else {
                        return const Center(child: Text('No movies found'));
                      }
                    },
                  ),
                ),
                SizedBox(
                  height: 250,
                  child: FutureBuilder(
                    future: context.read<MovieProvider>().getNowPlayingMovie(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return AnimatedOpacity(
                          opacity: 1,
                          duration: const Duration(milliseconds: 400),
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        );
                      } else if (snapshot.hasError) {
                        return Center(child: Text('Error: ${snapshot.error}'));
                      } else if (snapshot.hasData) {
                        final movies = snapshot.data!;
                        return MovieScrollWidget(
                          title: 'Now Playing',
                          onSeeAll: () {
                            Navigator.pushNamed(
                              context,
                              RouterName.category,
                              arguments: 'now_playing',
                            );
                          },
                          movieItems:
                              movies
                                  .take(10)
                                  .map(
                                    (movie) => MovieItem(
                                      imagePath:
                                          'https://image.tmdb.org/t/p/w500${movie.posterPath}',
                                      rating: movie.voteAverage.toStringAsFixed(
                                        1,
                                      ),
                                      movieId: movie.id,
                                      onTap:
                                          () => _navigateToMovieDetails(
                                            context,
                                            movie.id,
                                          ),
                                    ),
                                  )
                                  .toList(),
                        );
                      } else {
                        return const Center(child: Text('No movies found'));
                      }
                    },
                  ),
                ),
                SizedBox(
                  height: 250,
                  child: FutureBuilder(
                    future: context.read<MovieProvider>().getTopRatedMovie(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return AnimatedOpacity(
                          opacity: 1,
                          duration: const Duration(milliseconds: 400),
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        );
                      } else if (snapshot.hasError) {
                        return Center(child: Text('Error: ${snapshot.error}'));
                      } else if (snapshot.hasData) {
                        final movies = snapshot.data!;
                        return MovieScrollWidget(
                          title: 'Top Rated',
                          onSeeAll: () {
                            Navigator.pushNamed(
                              context,
                              RouterName.category,
                              arguments: 'top_rated',
                            );
                          },
                          movieItems:
                              movies
                                  .take(10)
                                  .map(
                                    (movie) => MovieItem(
                                      imagePath:
                                          'https://image.tmdb.org/t/p/w500${movie.posterPath}',
                                      rating: movie.voteAverage.toStringAsFixed(
                                        1,
                                      ),
                                      movieId: movie.id,
                                      onTap:
                                          () => _navigateToMovieDetails(
                                            context,
                                            movie.id,
                                          ),
                                    ),
                                  )
                                  .toList(),
                        );
                      } else {
                        return const Center(child: Text('No movies found'));
                      }
                    },
                  ),
                ),
                SizedBox(
                  height: 250,
                  child: FutureBuilder(
                    future: context.read<MovieProvider>().getUpcomingMovie(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return AnimatedOpacity(
                          opacity: 1,
                          duration: const Duration(milliseconds: 400),
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        );
                      } else if (snapshot.hasError) {
                        return Center(child: Text('Error: ${snapshot.error}'));
                      } else if (snapshot.hasData) {
                        final movies = snapshot.data!;
                        return MovieScrollWidget(
                          title: 'Upcoming',
                          onSeeAll: () {
                            Navigator.pushNamed(
                              context,
                              RouterName.category,
                              arguments: 'upcoming',
                            );
                          },
                          movieItems:
                              movies
                                  .take(10)
                                  .map(
                                    (movie) => MovieItem(
                                      imagePath:
                                          'https://image.tmdb.org/t/p/w500${movie.posterPath}',
                                      rating: movie.voteAverage.toStringAsFixed(
                                        1,
                                      ),
                                      movieId: movie.id,
                                      onTap:
                                          () => _navigateToMovieDetails(
                                            context,
                                            movie.id,
                                          ),
                                    ),
                                  )
                                  .toList(),
                        );
                      } else {
                        return const Center(child: Text('No movies found'));
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          // Fixed top navigation bar (TMDB style)
          _TopNavigationBar(),
        ],
      ),
    );
  }
}

// TMDB-style top navigation bar with gradient
class _TopNavigationBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70, // Fixed height in logical pixels
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.transparent, // Ensure it's not picking up random colors
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withOpacity(0.9),
            Colors.black.withOpacity(0.7),
            Colors.transparent,
          ],
        ),
      ),
      child: Row(
        children: [
          // Logo
          SizedBox(
            width: 35,
            height: 35,
            child: Image.asset(
              'assets/images/Type=Logo Default, Component=Logo.png',
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 24),
          // Menu items
          _TopMenuItem(label: 'Home', isActive: true, onTap: () {}),
          const SizedBox(width: 20),
          _TopMenuItem(
            label: 'Movies',
            isActive: false,
            onTap: () {
              Navigator.pushNamed(
                context,
                RouterName.category,
                arguments: 'popular',
              );
            },
          ),
          const SizedBox(width: 20),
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
                            fontSize: 14, // Fixed font size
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
                return SizedBox(
                  height: 40, // Ensure minimum height
                  child: ElevatedButton(
                    onPressed: () {
                      print("Sign In button clicked"); // Debug log
                      Navigator.of(context).pushNamed(RouterName.login);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xffE21221),
                      foregroundColor:
                          Colors.white, // Ensure ripple effect visible
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 0, // Let height be controlled by SizedBox
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      elevation: 0,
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

// Top menu item widget
class _TopMenuItem extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _TopMenuItem({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 8.w),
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
