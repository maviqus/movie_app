import 'package:flutter/material.dart';
import 'package:movie_app/core/models/movie_details_model.dart';
import 'package:movie_app/data/providers/movie_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:movie_app/core/models/movie_model.dart';

// Provider quản lý state và logic nghiệp vụ cho màn hình chi tiết phim
// Xử lý việc tải dữ liệu, quản lý trạng thái và thực hiện các hành động
class MovieDetailsProvider extends ChangeNotifier {
  final MovieProvider _movieProvider;
  bool _isLoading = false;
  MovieDetailsModel? movieDetails;
  List<Cast> _cast = [];
  List<Video> _videos = [];
  List<MovieModel> _similarMovies = [];
  String? _errorMessage;

  // Các trạng thái chi tiết
  bool _isLoadingCast = false;
  bool _isLoadingVideos = false;
  bool _hasLoadedCast = false;
  bool _hasLoadedVideos = false;
  bool _isLoadingAdditionalData = false;
  bool _hasLoadedAdditionalData = false;
  bool _isLoadingSimilar = false;
  bool _hasLoadedSimilar = false;

  MovieDetailsProvider(this._movieProvider);

  // Getters
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Cast> get cast => _cast;
  List<Video> get videos => _videos;
  List<MovieModel> get similarMovies => _similarMovies;
  bool get hasCast => _hasLoadedCast && _cast.isNotEmpty;
  bool get hasVideos => _hasLoadedVideos && _videos.isNotEmpty;
  bool get isLoadingAdditionalData => _isLoadingAdditionalData;
  bool get hasLoadedAdditionalData => _hasLoadedAdditionalData;
  bool get isLoadingSimilar => _isLoadingSimilar;
  bool get hasLoadedSimilar => _hasLoadedSimilar;

  bool _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  // Cập nhật UI an toàn
  void _safeNotifyListeners() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  // Tải thông tin cơ bản của phim
  Future<MovieDetailsModel> loadBasicMovieDetails(int movieId) async {
    if (_isLoading || movieId <= 0) {
      if (movieDetails != null) return movieDetails!;
      throw Exception("ID phim không hợp lệ hoặc đang tải dữ liệu");
    }

    try {
      _isLoading = true;
      _errorMessage = null;
      _safeNotifyListeners();

      MovieDetailsModel data = await _movieProvider.getMovieDetails(movieId);
      movieDetails = data;
      _isLoading = false;
      _safeNotifyListeners();
      return data;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Không thể tải thông tin phim: $e';
      _safeNotifyListeners();
      rethrow;
    }
  }

  // Tải đầy đủ thông tin bổ sung (diễn viên, video)
  Future<void> loadFullMovieDetails(int movieId) async {
    if (_hasLoadedAdditionalData || _isLoadingAdditionalData) return;

    _isLoadingAdditionalData = true;
    _safeNotifyListeners();

    try {
      await Future.wait([_loadCast(movieId), _loadVideos(movieId)]);
      _hasLoadedAdditionalData = true;
      _isLoadingAdditionalData = false;
      _safeNotifyListeners();
    } catch (e) {
      _isLoadingAdditionalData = false;
      _errorMessage = 'Không thể tải một số thông tin phim: $e';
      _safeNotifyListeners();
    }
  }

  // Tải thông tin diễn viên
  Future<void> _loadCast(int movieId) async {
    if (_hasLoadedCast || _isLoadingCast) return;

    try {
      _isLoadingCast = true;
      _cast = await _movieProvider.getMovieCredits(movieId);
      _hasLoadedCast = true;
      _isLoadingCast = false;
    } catch (e) {
      _isLoadingCast = false;
      _errorMessage = 'Không thể tải thông tin diễn viên: $e';
    }
  }

  // Tải thông tin video
  Future<void> _loadVideos(int movieId) async {
    if (_hasLoadedVideos || _isLoadingVideos) return;

    try {
      _isLoadingVideos = true;
      _videos = await _movieProvider.getMovieVideos(movieId);
      _hasLoadedVideos = true;
      _isLoadingVideos = false;
    } catch (e) {
      _isLoadingVideos = false;
      _errorMessage = 'Không thể tải thông tin video: $e';
    }
  }

  // Tải phim tương tự
  Future<void> loadSimilarMovies(int movieId) async {
    if (_hasLoadedSimilar || _isLoadingSimilar) return;

    _isLoadingSimilar = true;
    _safeNotifyListeners();

    try {
      List<MovieModel> allSimilarMovies = await _movieProvider.getSimilarMovies(
        movieId,
      );
      _similarMovies = allSimilarMovies.take(20).toList(); // Giới hạn 20 phim
      _hasLoadedSimilar = true;
      _isLoadingSimilar = false;
      _safeNotifyListeners();
    } catch (e) {
      _isLoadingSimilar = false;
      _errorMessage = 'Không thể tải phim tương tự: $e';
      _safeNotifyListeners();
    }
  }

  // Mở video YouTube
  Future<void> launchYoutubeVideo(String videoKey) async {
    final Uri url = Uri.parse('https://www.youtube.com/watch?v=$videoKey');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      _errorMessage = 'Không thể mở video';
      _safeNotifyListeners();
    }
  }

  // Xóa thông báo lỗi
  void clearError() {
    _errorMessage = null;
    _safeNotifyListeners();
  }
}
