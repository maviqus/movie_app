import 'dart:convert';
import 'package:http/http.dart' as http;

// Service xử lý các request API liên quan đến phim
// Gọi trực tiếp đến TMDB API để lấy dữ liệu phim
class MovieService {
  static Future<Map> getPopularMovie({int page = 1}) async {
    try {
      var token =
          'eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiIyMGMxOTRiYzJmMTFiZmMyOTMxN2I5YWE5ZDQyMjA5OSIsIm5iZiI6MTc1MTI4ODg2MS4wMTUsInN1YiI6IjY4NjI4YzFkMTBmZWEzOWI4NjdiNTE3MiIsInNjb3BlcyI6WyJhcGlfcmVhZCJdLCJ2ZXJzaW9uIjoxfQ.8_LqfmFDrGttbVySGI5i5uMhldZ1yojESPA83FRbiDE';
      var url = Uri.parse(
        'https://api.themoviedb.org/3/movie/popular?language=en-US&page=$page',
      );
      var respone = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (respone.statusCode != 200) {
        throw Exception(
          'Failed to load movies. Status code: ${respone.statusCode}',
        );
      }

      final body = respone.body;
      Map data = jsonDecode(body);
      return data;
    } catch (e) {
      rethrow;
    }
  }

  static Future<Map> getNowPlayingMovie({int page = 1}) async {
    try {
      var token =
          'eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiIyMGMxOTRiYzJmMTFiZmMyOTMxN2I5YWE5ZDQyMjA5OSIsIm5iZiI6MTc1MTI4ODg2MS4wMTUsInN1YiI6IjY4NjI4YzFkMTBmZWEzOWI4NjdiNTE3MiIsInNjb3BlcyI6WyJhcGlfcmVhZCJdLCJ2ZXJzaW9uIjoxfQ.8_LqfmFDrGttbVySGI5i5uMhldZ1yojESPA83FRbiDE';
      var url = Uri.parse(
        'https://api.themoviedb.org/3/movie/now_playing?language=en-US&page=$page',
      );
      var respone = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (respone.statusCode != 200) {
        throw Exception(
          'Failed to load movies. Status code: ${respone.statusCode}',
        );
      }

      final body = respone.body;
      Map data = jsonDecode(body);
      return data;
    } catch (e) {
      rethrow;
    }
  }

  static Future<Map> getTopRatedMovie({int page = 1}) async {
    try {
      var token =
          'eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiIyMGMxOTRiYzJmMTFiZmMyOTMxN2I5YWE5ZDQyMjA5OSIsIm5iZiI6MTc1MTI4ODg2MS4wMTUsInN1YiI6IjY4NjI4YzFkMTBmZWEzOWI4NjdiNTE3MiIsInNjb3BlcyI6WyJhcGlfcmVhZCJdLCJ2ZXJzaW9uIjoxfQ.8_LqfmFDrGttbVySGI5i5uMhldZ1yojESPA83FRbiDE';
      var url = Uri.parse(
        'https://api.themoviedb.org/3/movie/top_rated?language=en-US&page=$page',
      );
      var respone = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (respone.statusCode != 200) {
        throw Exception(
          'Failed to load movies. Status code: ${respone.statusCode}',
        );
      }

      final body = respone.body;
      Map data = jsonDecode(body);
      return data;
    } catch (e) {
      rethrow;
    }
  }

  static Future<Map> getUpcomingMovie({int page = 1}) async {
    try {
      var token =
          'eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiIyMGMxOTRiYzJmMTFiZmMyOTMxN2I5YWE5ZDQyMjA5OSIsIm5iZiI6MTc1MTI4ODg2MS4wMTUsInN1YiI6IjY4NjI4YzFkMTBmZWEzOWI4NjdiNTE3MiIsInNjb3BlcyI6WyJhcGlfcmVhZCJdLCJ2ZXJzaW9uIjoxfQ.8_LqfmFDrGttbVySGI5i5uMhldZ1yojESPA83FRbiDE';
      var url = Uri.parse(
        'https://api.themoviedb.org/3/movie/upcoming?language=en-US&page=$page',
      );
      var respone = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (respone.statusCode != 200) {
        throw Exception(
          'Failed to load movies. Status code: ${respone.statusCode}',
        );
      }

      final body = respone.body;
      Map data = jsonDecode(body);
      return data;
    } catch (e) {
      rethrow;
    }
  }

  // Discover movies with filters (for banner - theatrical releases)
  static Future<Map> getDiscoverMovies({
    int page = 1,
    String? minDate,
    String? maxDate,
  }) async {
    try {
      var token =
          'eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiIyMGMxOTRiYzJmMTFiZmMyOTMxN2I5YWE5ZDQyMjA5OSIsIm5iZiI6MTc1MTI4ODg2MS4wMTUsInN1YiI6IjY4NjI4YzFkMTBmZWEzOWI4NjdiNTE3MiIsInNjb3BlcyI6WyJhcGlfcmVhZCJdLCJ2ZXJzaW9uIjoxfQ.8_LqfmFDrGttbVySGI5i5uMhldZ1yojESPA83FRbiDE';

      // Default to last 30 days to next 30 days if not provided
      final now = DateTime.now();
      final defaultMinDate = now.subtract(const Duration(days: 30));
      final defaultMaxDate = now.add(const Duration(days: 30));

      final formattedMinDate =
          minDate ??
          '${defaultMinDate.year}-${defaultMinDate.month.toString().padLeft(2, '0')}-${defaultMinDate.day.toString().padLeft(2, '0')}';
      final formattedMaxDate =
          maxDate ??
          '${defaultMaxDate.year}-${defaultMaxDate.month.toString().padLeft(2, '0')}-${defaultMaxDate.day.toString().padLeft(2, '0')}';

      var url = Uri.parse(
        'https://api.themoviedb.org/3/discover/movie?include_adult=false&include_video=false&language=en-US&page=$page&sort_by=popularity.desc&with_release_type=2|3&release_date.gte=$formattedMinDate&release_date.lte=$formattedMaxDate',
      );

      var response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Failed to load discover movies. Status code: ${response.statusCode}',
        );
      }

      final body = response.body;
      Map data = jsonDecode(body);
      return data;
    } catch (e) {
      rethrow;
    }
  }

  //.env

  static Future<Map> getMovieDetails(int movieId) async {
    try {
      var token =
          'eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiIyMGMxOTRiYzJmMTFiZmMyOTMxN2I5YWE5ZDQyMjA5OSIsIm5iZiI6MTc1MTI4ODg2MS4wMTUsInN1YiI6IjY4NjI4YzFkMTBmZWEzOWI4NjdiNTE3MiIsInNjb3BlcyI6WyJhcGlfcmVhZCJdLCJ2ZXJzaW9uIjoxfQ.8_LqfmFDrGttbVySGI5i5uMhldZ1yojESPA83FRbiDE';
      var url = Uri.parse(
        'https://api.themoviedb.org/3/movie/$movieId?language=en-US',
      );
      var response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      final body = response.body;
      Map data = jsonDecode(body);
      return data;
    } catch (e) {
      rethrow;
    }
  }

  static Future<Map> getMovieCredits(int movieId) async {
    try {
      var token =
          'eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiIyMGMxOTRiYzJmMTFiZmMyOTMxN2I5YWE5ZDQyMjA5OSIsIm5iZiI6MTc1MTI4ODg2MS4wMTUsInN1YiI6IjY4NjI4YzFkMTBmZWEzOWI4NjdiNTE3MiIsInNjb3BlcyI6WyJhcGlfcmVhZCJdLCJ2ZXJzaW9uIjoxfQ.8_LqfmFDrGttbVySGI5i5uMhldZ1yojESPA83FRbiDE';
      var url = Uri.parse(
        'https://api.themoviedb.org/3/movie/$movieId/credits?language=en-US',
      );
      var response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      final body = response.body;
      Map data = jsonDecode(body);
      return data;
    } catch (e) {
      rethrow;
    }
  }

  static Future<Map> getMovieVideos(int movieId) async {
    try {
      var token =
          'eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiIyMGMxOTRiYzJmMTFiZmMyOTMxN2I5YWE5ZDQyMjA5OSIsIm5iZiI6MTc1MTI4ODg2MS4wMTUsInN1YiI6IjY4NjI4YzFkMTBmZWEzOWI4NjdiNTE3MiIsInNjb3BlcyI6WyJhcGlfcmVhZCJdLCJ2ZXJzaW9uIjoxfQ.8_LqfmFDrGttbVySGI5i5uMhldZ1yojESPA83FRbiDE';
      var url = Uri.parse(
        'https://api.themoviedb.org/3/movie/$movieId/videos?language=en-US',
      );
      var response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      final body = response.body;
      Map data = jsonDecode(body);
      return data;
    } catch (e) {
      rethrow;
    }
  }

  static Future<Map> getSimilarMovies(int movieId) async {
    try {
      var token =
          'eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiIyMGMxOTRiYzJmMTFiZmMyOTMxN2I5YWE5ZDQyMjA5OSIsIm5iZiI6MTc1MTI4ODg2MS4wMTUsInN1YiI6IjY4NjI4YzFkMTBmZWEzOWI4NjdiNTE3MiIsInNjb3BlcyI6WyJhcGlfcmVhZCJdLCJ2ZXJzaW9uIjoxfQ.8_LqfmFDrGttbVySGI5i5uMhldZ1yojESPA83FRbiDE';
      var url = Uri.parse(
        'https://api.themoviedb.org/3/movie/$movieId/similar?language=en-US&page=1',
      );
      var response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Failed to load similar movies: Status code ${response.statusCode}',
        );
      }

      final body = response.body;
      Map data = jsonDecode(body);
      return data;
    } catch (e) {
      rethrow;
    }
  }

  // Tìm kiếm phim theo từ khóa
  static Future<Map> searchMovies(String query, {int page = 1}) async {
    try {
      var token =
          'eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiIyMGMxOTRiYzJmMTFiZmMyOTMxN2I5YWE5ZDQyMjA5OSIsIm5iZiI6MTc1MTI4ODg2MS4wMTUsInN1YiI6IjY4NjI4YzFkMTBmZWEzOWI4NjdiNTE3MiIsInNjb3BlcyI6WyJhcGlfcmVhZCJdLCJ2ZXJzaW9uIjoxfQ.8_LqfmFDrGttbVySGI5i5uMhldZ1yojESPA83FRbiDE';
      var url = Uri.parse(
        'https://api.themoviedb.org/3/search/movie?query=${Uri.encodeComponent(query)}&language=en-US&page=$page',
      );
      var response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Failed to search movies. Status code: ${response.statusCode}',
        );
      }

      final body = response.body;
      Map data = jsonDecode(body);
      return data;
    } catch (e) {
      rethrow;
    }
  }
}
