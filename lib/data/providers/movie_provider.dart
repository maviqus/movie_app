import 'package:flutter/material.dart';
import 'package:movie_app/core/models/movie_details_model.dart';
import 'package:movie_app/core/models/movie_model.dart';
import 'package:movie_app/data/services/movie_service.dart';

// Provider quản lý việc tải dữ liệu phim từ API
// Cung cấp các phương thức để lấy phim phổ biến, đang chiếu, top đánh giá, sắp ra mắt và chi tiết phim
class MovieProvider extends ChangeNotifier {
  Future<List<MovieModel>> getPopularMovie({int page = 1}) async {
    try {
      Map data = await MovieService.getPopularMovie(page: page);
      List result = data['results'];
      List<MovieModel> items =
          result.map((e) => MovieModel.fromMap(e)).toList();
      return items;
    } catch (e) {
      rethrow;
    }
  }

  Future<List<MovieModel>> getNowPlayingMovie({int page = 1}) async {
    try {
      Map data = await MovieService.getNowPlayingMovie(page: page);
      List result = data['results'];
      List<MovieModel> items =
          result.map((e) => MovieModel.fromMap(e)).toList();
      return items;
    } catch (e) {
      rethrow;
    }
  }

  Future<List<MovieModel>> getTopRatedMovie({int page = 1}) async {
    try {
      Map data = await MovieService.getTopRatedMovie(page: page);
      List result = data['results'];
      List<MovieModel> items =
          result.map((e) => MovieModel.fromMap(e)).toList();
      return items;
    } catch (e) {
      rethrow;
    }
  }

  Future<List<MovieModel>> getUpcomingMovie({int page = 1}) async {
    try {
      Map data = await MovieService.getUpcomingMovie(page: page);
      List result = data['results'];
      List<MovieModel> items =
          result.map((e) => MovieModel.fromMap(e)).toList();
      return items;
    } catch (e) {
      rethrow;
    }
  }

  // Discover movies with theatrical releases (for banner)
  Future<List<MovieModel>> getDiscoverMovies({
    int page = 1,
    String? minDate,
    String? maxDate,
  }) async {
    try {
      Map data = await MovieService.getDiscoverMovies(
        page: page,
        minDate: minDate,
        maxDate: maxDate,
      );
      List result = data['results'];
      List<MovieModel> items =
          result.map((e) => MovieModel.fromMap(e)).toList();
      return items;
    } catch (e) {
      rethrow;
    }
  }

  Future<MovieDetailsModel> getMovieDetails(int movieId) async {
    try {
      Map data = await MovieService.getMovieDetails(movieId);
      Map<String, dynamic> detailsData = Map<String, dynamic>.from(data);
      MovieDetailsModel result = MovieDetailsModel.fromMap(detailsData, [], []);
      return result;
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Video>> getMovieVideos(int movieId) async {
    try {
      Map videosData = await MovieService.getMovieVideos(movieId);
      List<Video> videos =
          ((videosData['results'] as List?) ?? [])
              .where((v) => v['site'] == 'YouTube')
              .map((e) => Video.fromJson(Map<String, dynamic>.from(e)))
              .toList();

      return videos;
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Cast>> getMovieCredits(int movieId) async {
    try {
      Map creditsData = await MovieService.getMovieCredits(movieId);
      List<Cast> cast =
          ((creditsData['cast'] as List?) ?? [])
              .take(10)
              .map((e) => Cast.fromMap(Map<String, dynamic>.from(e)))
              .toList();
      return cast;
    } catch (e) {
      rethrow;
    }
  }

  Future<List<MovieModel>> getSimilarMovies(int movieId) async {
    try {
      Map data = await MovieService.getSimilarMovies(movieId);
      List result = data['results'];
      List<MovieModel> items =
          result.map((e) => MovieModel.fromMap(e)).toList();
      return items;
    } catch (e) {
      rethrow;
    }
  }

  // Tìm kiếm phim theo từ khóa
  Future<List<MovieModel>> searchMovies(String query, {int page = 1}) async {
    try {
      if (query.trim().isEmpty) {
        return [];
      }

      Map data = await MovieService.searchMovies(query, page: page);
      List result = data['results'];
      List<MovieModel> items =
          result.map((e) => MovieModel.fromMap(e)).toList();
      return items;
    } catch (e) {
      rethrow;
    }
  }
}
