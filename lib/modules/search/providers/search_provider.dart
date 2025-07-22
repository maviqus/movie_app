import 'package:flutter/material.dart';
import 'package:movie_app/core/models/movie_model.dart';
import 'package:movie_app/data/providers/movie_provider.dart';

// Provider quản lý trạng thái tìm kiếm phim
// Xử lý việc tìm kiếm, lưu trữ kết quả và quản lý các trạng thái tìm kiếm
class SearchProvider extends ChangeNotifier {
  final MovieProvider _movieProvider;

  // Trạng thái tìm kiếm
  bool _isLoading = false;
  String _query = '';
  List<MovieModel> _searchResults = [];
  String? _errorMessage;
  int _currentPage = 1;
  bool _hasMoreResults = true;

  // Từ khóa tìm kiếm gần đây
  List<String> _recentSearches = [];

  // Constructor
  SearchProvider(this._movieProvider);

  // Getters
  bool get isLoading => _isLoading;
  String get query => _query;
  List<MovieModel> get searchResults => _searchResults;
  String? get errorMessage => _errorMessage;
  bool get hasResults => _searchResults.isNotEmpty;
  bool get hasMoreResults => _hasMoreResults;
  List<String> get recentSearches => _recentSearches;
  bool get hasRecentSearches => _recentSearches.isNotEmpty;

  // Tìm kiếm phim
  Future<void> searchMovies(String query, {bool newSearch = true}) async {
    if (query.trim().isEmpty) return;

    // Guard: Không tìm kiếm nếu đang có một tiến trình đang chạy.
    if (_isLoading) return;

    if (newSearch) {
      _query = query;
      _currentPage = 1;
      _searchResults = [];
      _hasMoreResults = true;

      // Thêm vào lịch sử tìm kiếm
      if (!_recentSearches.contains(query)) {
        _recentSearches = [query, ..._recentSearches.take(9)];
        notifyListeners();
      }
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await _movieProvider.searchMovies(
        query,
        page: _currentPage,
      );

      if (results.isEmpty) {
        _hasMoreResults = false;
      } else {
        _searchResults.addAll(results);
        _currentPage++;
      }
    } catch (e) {
      _errorMessage = 'Không thể tìm kiếm phim: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Tải thêm kết quả tìm kiếm
  Future<void> loadMoreResults() async {
    if (_isLoading || !_hasMoreResults) return;
    await searchMovies(_query, newSearch: false);
  }

  // Xóa tất cả kết quả tìm kiếm
  void clearSearchResults() {
    _searchResults = [];
    _query = '';
    _currentPage = 1;
    _hasMoreResults = true;
    _errorMessage = null;
    notifyListeners();
  }

  // Xóa một từ khóa tìm kiếm gần đây
  void removeRecentSearch(String search) {
    _recentSearches.remove(search);
    notifyListeners();
  }

  // Xóa tất cả lịch sử tìm kiếm
  void clearRecentSearches() {
    _recentSearches = [];
    notifyListeners();
  }
}
