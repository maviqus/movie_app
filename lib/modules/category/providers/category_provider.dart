import 'dart:async';

import 'package:flutter/material.dart';
import 'package:movie_app/core/models/movie_model.dart';
import 'package:movie_app/data/providers/movie_provider.dart';

class CategoryProvider extends ChangeNotifier {
  final MovieProvider _movieProvider;
  final StreamController<List<MovieModel>> _movieController =
      StreamController<List<MovieModel>>.broadcast();

  int _currentPage = 1;
  List<MovieModel> newMovies = [];
  String _movieType = "now_playing";
  bool _isLoading = false;
  bool _hasError = false;
  bool _isLoadingMore = false;
  bool _hasReachedEnd = false;
  String? _errorMessage;

  CategoryProvider(this._movieProvider);

  // Getters
  Stream<List<MovieModel>> get movieStream => _movieController.stream;
  int get currentPage => _currentPage;
  bool get isLoading => _isLoading;
  bool get hasError => _hasError;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasReachedEnd => _hasReachedEnd;
  String? get errorMessage => _errorMessage;

  Future<void> loadMovie({
    String movieType = "now_playing",
    bool isRefresh = false,
  }) async {
    // Ngăn các cuộc gọi đồng thời
    if ((_isLoading || _isLoadingMore) && !isRefresh) return;
    if (_hasReachedEnd && !isRefresh) return;

    _hasError = false;
    _errorMessage = null;

    if (isRefresh) {
      _currentPage = 1;
      _hasReachedEnd = false;
      _isLoading = true;
    } else {
      _isLoadingMore = true;
    }
    _movieType = movieType;
    if (!_isDisposed) {
      notifyListeners();
    }

    try {
      List<MovieModel> movies;
      switch (_movieType) {
        case 'now_playing':
          movies = await _movieProvider.getNowPlayingMovie(page: _currentPage);
          break;
        case 'top_rated':
          movies = await _movieProvider.getTopRatedMovie(page: _currentPage);
          break;
        case 'upcoming':
          movies = await _movieProvider.getUpcomingMovie(page: _currentPage);
          break;
        default:
          movies = await _movieProvider.getPopularMovie(page: _currentPage);
          break;
      }

      if (movies.isEmpty) {
        _hasReachedEnd = true;
      } else {
        if (isRefresh) {
          newMovies = movies;
        } else {
          newMovies.addAll(movies);
        }
        _currentPage++;
      }

      _movieController.sink.add(List.from(newMovies));
    } catch (e) {
      _hasError = true;
      _errorMessage = e.toString();
      _movieController.sink.addError(e);
      _movieController.sink.addError(e);
    } finally {
      if (!_isDisposed) {
        _isLoading = false;
        _isLoadingMore = false;
        notifyListeners();
      }
    }
  }

  Future<void> refreshMovies({String? movieType}) async {
    final type = movieType ?? _movieType;
    await loadMovie(movieType: type, isRefresh: true);
  }

  Future<void> loadMoreMovies() async {
    await loadMovie(movieType: _movieType);
  }

  Future<void> retryLoadMore() async {
    if (_hasError) {
      _hasError = false; // Reset error state before retrying
      notifyListeners();
      await loadMoreMovies();
    }
  }

  bool _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true;
    _movieController.close();
    super.dispose();
  }
}
