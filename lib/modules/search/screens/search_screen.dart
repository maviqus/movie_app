import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:movie_app/modules/home_page_code/widgets/movie_items.dart';
import 'package:movie_app/modules/search/providers/search_provider.dart';
import 'package:movie_app/routers/router_name.dart';
import 'package:provider/provider.dart';
import 'dart:async';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  final ScrollController _scrollController = ScrollController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocus.requestFocus();
    });
    _scrollController.addListener(_onScroll);
    _searchController.addListener(_onSearchChanged); // Thêm listener
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged); // Xóa listener
    _debounce?.cancel();
    _searchController.dispose();
    _searchFocus.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final provider = context.read<SearchProvider>();
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      provider.loadMoreResults();
    }
  }

  void _onSearch(String query) {
    context.read<SearchProvider>().searchMovies(query);
  }

  void _onClear() {
    _searchController.clear();
    context.read<SearchProvider>().clearSearchResults();
  }

  void _onRecentTap(String query) {
    _searchController.text = query;
    context.read<SearchProvider>().searchMovies(query);
  }

  void _onRemoveRecent(String query) {
    context.read<SearchProvider>().removeRecentSearch(query);
  }

  void _onClearRecent() {
    context.read<SearchProvider>().clearRecentSearches();
  }

  void _navigateToMovieDetails(int movieId) {
    Navigator.pushNamed(context, RouterName.movieDetails, arguments: movieId);
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (_searchController.text.isNotEmpty) {
        _onSearch(_searchController.text);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff181A20),
      appBar: AppBar(
        backgroundColor: const Color(0xff181A20),
        elevation: 0,
        title: TextField(
          controller: _searchController,
          focusNode: _searchFocus,
          style: GoogleFonts.urbanist(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Tìm kiếm phim...',
            hintStyle: GoogleFonts.urbanist(color: Colors.grey),
            border: InputBorder.none,
            suffixIcon: IconButton(
              icon: const Icon(Icons.clear, color: Colors.grey),
              onPressed: _onClear,
            ),
          ),
          onSubmitted: _onSearch,
          textInputAction: TextInputAction.search,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () => _onSearch(_searchController.text),
          ),
        ],
      ),
      body: Builder(
        builder: (context) {
          final searchProvider = context.watch<SearchProvider>();

          if (searchProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.redAccent),
            );
          }

          if (searchProvider.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    searchProvider.errorMessage ?? 'Có lỗi xảy ra',
                    style: GoogleFonts.urbanist(color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => _onSearch(_searchController.text),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                    ),
                    child: Text('Thử lại', style: GoogleFonts.urbanist()),
                  ),
                ],
              ),
            );
          }

          final results = searchProvider.searchResults;

          if (results.isNotEmpty) {
            return GridView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.7,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: results.length + (searchProvider.isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == results.length) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.redAccent),
                  );
                }
                final movie = results[index];
                final rating =
                    movie.voteAverage > 0
                        ? movie.voteAverage.toStringAsFixed(1)
                        : 'N/A';
                return MovieItem(
                  imagePath:
                      movie.posterPath.isNotEmpty
                          ? 'https://image.tmdb.org/t/p/w500${movie.posterPath}'
                          : 'https://via.placeholder.com/500x750?text=No+Image',
                  rating: rating,
                  movieId: movie.id,
                  onTap: () => _navigateToMovieDetails(movie.id),
                );
              },
            );
          }

          if (searchProvider.query.isNotEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_off, size: 64, color: Colors.grey[700]),
                  const SizedBox(height: 16),
                  Text(
                    'Không tìm thấy kết quả cho "${searchProvider.query}"',
                    style: GoogleFonts.urbanist(color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          if (searchProvider.hasRecentSearches) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Tìm kiếm gần đây',
                        style: GoogleFonts.urbanist(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: _onClearRecent,
                        child: Text(
                          'Xóa tất cả',
                          style: GoogleFonts.urbanist(color: Colors.redAccent),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: searchProvider.recentSearches.length,
                    itemBuilder: (context, index) {
                      final search = searchProvider.recentSearches[index];
                      return ListTile(
                        leading: const Icon(Icons.history, color: Colors.grey),
                        title: Text(
                          search,
                          style: GoogleFonts.urbanist(color: Colors.white),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.close, color: Colors.grey),
                          onPressed: () => _onRemoveRecent(search),
                        ),
                        onTap: () => _onRecentTap(search),
                      );
                    },
                  ),
                ),
              ],
            );
          }

          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search, size: 64, color: Colors.grey[700]),
                const SizedBox(height: 16),
                Text(
                  'Tìm kiếm phim yêu thích của bạn',
                  style: GoogleFonts.urbanist(
                    color: Colors.white,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
