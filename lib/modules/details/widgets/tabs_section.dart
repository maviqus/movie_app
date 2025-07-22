// Widget quản lý và hiển thị các tab trên màn hình chi tiết phim
// Bao gồm tab Trailers (Trailer), More Like This (Phim tương tự) và Comments (Bình luận)
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:movie_app/modules/details/providers/movie_details_provider.dart';
import 'package:movie_app/modules/details/widgets/loading/movie_detail_trailers_loading.dart';
import 'package:movie_app/modules/details/widgets/trailers_section_widget.dart';
import 'package:movie_app/routers/router_name.dart';
import 'package:provider/provider.dart';

class TabsSection extends StatefulWidget {
  final TabController tabController;
  const TabsSection({super.key, required this.tabController});

  @override
  State<TabsSection> createState() => _TabsSectionState();
}

class _TabsSectionState extends State<TabsSection> {
  bool _hasRequestedSimilar = false;
  int _currentTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _currentTabIndex = widget.tabController.index;
    widget.tabController.addListener(_handleTabChange);
  }

  void _handleTabChange() {
    if (_currentTabIndex != widget.tabController.index) {
      setState(() {
        _currentTabIndex = widget.tabController.index;
      });
    }

    if (widget.tabController.index == 1 && !_hasRequestedSimilar) {
      final provider = context.read<MovieDetailsProvider>();
      final movieId = provider.movieDetails?.id;

      if (movieId != null &&
          movieId > 0 &&
          !provider.hasLoadedSimilar &&
          !provider.isLoadingSimilar) {
        _hasRequestedSimilar = true;

        Future.microtask(() {
          if (mounted) {
            provider.loadSimilarMovies(movieId);
          }
        });
      }
    }
  }

  @override
  void dispose() {
    widget.tabController.removeListener(_handleTabChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TabBar(
          controller: widget.tabController,
          dividerColor: Colors.transparent,
          indicatorColor: const Color(0xffE21221),
          indicatorWeight: 3,
          labelColor: const Color(0xffE21221),
          unselectedLabelColor: Colors.white,
          labelStyle: GoogleFonts.urbanist(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
          unselectedLabelStyle: GoogleFonts.urbanist(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
          tabs: const [
            Tab(text: 'Trailers'),
            Tab(text: 'More Like This'),
            Tab(text: 'Comments'),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 300,
          child: Consumer<MovieDetailsProvider>(
            builder: (context, provider, _) {
              if (_currentTabIndex == 0) {
                return _buildTrailersTab(provider);
              } else if (_currentTabIndex == 1) {
                return _buildSimilarMoviesTab(provider);
              } else {
                return Center(
                  child: Text(
                    'Coming soon',
                    style: GoogleFonts.urbanist(color: Colors.white),
                  ),
                );
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTrailersTab(MovieDetailsProvider provider) {
    if (provider.hasVideos) {
      final trailerVideos =
          provider.videos
              .where(
                (v) =>
                    v.site.toLowerCase() == 'youtube' &&
                    v.type.toLowerCase() == 'trailer',
              )
              .toList();

      return TrailersSectionWidget(
        videos: trailerVideos,
        onVideoTap: provider.launchYoutubeVideo,
      );
    } else if (provider.isLoadingAdditionalData) {
      return const MovieDetailTrailersLoading();
    } else {
      return Center(
        child: Text(
          'No trailers available',
          style: GoogleFonts.urbanist(color: Colors.white70),
        ),
      );
    }
  }

  Widget _buildSimilarMoviesTab(MovieDetailsProvider provider) {
    // Fixed the missing implementation
    if (provider.isLoadingSimilar) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null &&
        provider.similarMovies.isEmpty &&
        provider.hasLoadedSimilar) {
      return Center(
        child: Text(
          'Error loading similar movies',
          style: GoogleFonts.urbanist(color: Colors.redAccent),
        ),
      );
    }

    if (!provider.hasLoadedSimilar && !provider.isLoadingSimilar) {
      return Center(
        child: Text(
          'Loading similar movies...',
          style: GoogleFonts.urbanist(color: Colors.white70),
        ),
      );
    }

    final validMovies =
        provider.similarMovies
            .where(
              (movie) =>
                  movie.posterPath.trim().isNotEmpty &&
                  movie.posterPath.trim().toLowerCase() != 'null' &&
                  movie.posterPath.trim() != '/null',
            )
            .take(8)
            .toList();

    if (validMovies.isEmpty && provider.hasLoadedSimilar) {
      return Center(
        child: Text(
          'No similar movies found',
          style: GoogleFonts.urbanist(color: Colors.white70),
        ),
      );
    }

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.7,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      padding: const EdgeInsets.all(12),
      itemCount: validMovies.length,
      itemBuilder: (context, index) {
        final movie = validMovies[index];
        final rating =
            movie.voteAverage > 0
                ? movie.voteAverage.toStringAsFixed(1)
                : 'N/A';

        return GestureDetector(
          onTap: () {
            // Use safe navigation
            final currentMovieId = provider.movieDetails?.id;
            if (currentMovieId == movie.id) return;

            // Safe navigation with Future.delayed
            Future.delayed(const Duration(milliseconds: 100), () {
              if (!mounted) return;

              Navigator.pushNamed(
                context,
                RouterName.movieDetails,
                arguments: movie.id,
              );
            });
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  'https://image.tmdb.org/t/p/w500${movie.posterPath}',
                  fit: BoxFit.cover,
                  errorBuilder:
                      (_, __, ___) => Container(
                        color: Colors.grey[900],
                        child: const Icon(
                          Icons.broken_image,
                          color: Colors.white54,
                        ),
                      ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE21221),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      rating,
                      style: GoogleFonts.urbanist(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
