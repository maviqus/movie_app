import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:movie_app/core/utils/responsize_utils.dart';
import 'package:movie_app/core/widgets/button_logo_widget.dart';
import 'package:movie_app/data/providers/movie_provider.dart';
import 'package:movie_app/modules/home_page_code/widgets/movie_items.dart';
import 'package:movie_app/modules/home_page_code/widgets/movie_scroll_widget.dart';
import 'package:movie_app/modules/noti/providers/notification_provider.dart';
import 'package:movie_app/routers/router_name.dart';
import 'package:provider/provider.dart';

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
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              height: 400,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/Image.png'),
                  fit: BoxFit.cover,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 110.h),
                    Row(
                      children: [
                        SizedBox(
                          width: 32.w,
                          height: 32.h,
                          child: Image.asset(
                            'assets/images/Type=Logo Default, Component=Logo.png',
                            fit: BoxFit.cover,
                          ),
                        ),
                        Spacer(),

                        IconButton(
                          icon: Icon(
                            Icons.search_outlined,
                            color: Colors.white,
                          ),
                          onPressed: () {
                            Navigator.pushNamed(context, RouterName.search);
                          },
                        ),
                        SizedBox(width: 20.w),
                        Consumer<NotificationProvider>(
                          builder: (context, provider, child) {
                            return Stack(
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.notifications_outlined,
                                    color: Colors.white,
                                  ),
                                  onPressed: () {
                                    Navigator.pushNamed(
                                      context,
                                      RouterName.notification,
                                    );
                                  },
                                ),
                                if (provider.unreadCount > 0)
                                  Positioned(
                                    right: 8,
                                    top: 8,
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: BoxDecoration(
                                        color: Colors.red,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      constraints: const BoxConstraints(
                                        minWidth: 18,
                                        minHeight: 18,
                                      ),
                                      child: Text(
                                        '${provider.unreadCount}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                    Spacer(),
                    Text(
                      'Dr. Strange 2',
                      style: GoogleFonts.urbanist(
                        fontWeight: FontWeight.w700,
                        fontSize: 24,
                        color: Color(0xffFFFFFF),
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Action, Superhero, Science Fiction, ...',
                      style: GoogleFonts.urbanist(
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                        color: Color(0xffFFFFFF),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      children: [
                        ButtonLogoWidget(
                          logo: Image.asset(
                            'assets/images/Play.png',
                            height: 16.h,
                          ),
                          text: 'Play',
                          textStyle: GoogleFonts.urbanist(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xffFFFFFF),
                          ),
                          borderColor: Colors.transparent,
                          width: 120.w,
                          height: 32.h,
                          color: Color(0xffE21221),
                          onTap: () {},
                        ),
                        SizedBox(width: 28.w),
                        ButtonLogoWidget(
                          logo: Image.asset(
                            'assets/images/Vector.png',
                            height: 16,
                            color: Colors.white,
                          ),
                          text: 'My List',
                          textStyle: GoogleFonts.urbanist(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xffFFFFFF),
                          ),
                          borderColor: Colors.white,
                          borderWidth: 2,
                          width: 120.w,
                          height: 32.h,
                          color: Colors.transparent,
                          onTap: () {},
                        ),
                      ],
                    ),
                    SizedBox(height: 24.h),
                  ],
                ),
              ),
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
                      child: const Center(child: CircularProgressIndicator()),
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
                                  rating: movie.voteAverage.toStringAsFixed(1),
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
                      child: const Center(child: CircularProgressIndicator()),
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
                                  rating: movie.voteAverage.toStringAsFixed(1),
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
                      child: const Center(child: CircularProgressIndicator()),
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
                                  rating: movie.voteAverage.toStringAsFixed(1),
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
                      child: const Center(child: CircularProgressIndicator()),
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
                                  rating: movie.voteAverage.toStringAsFixed(1),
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
    );
  }
}
