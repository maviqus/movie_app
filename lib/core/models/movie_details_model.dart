class MovieDetailsModel {
  final int id;
  final String title;
  final String overview;
  final String posterPath;
  final String backdropPath;
  final String releaseDate;
  final double voteAverage;
  final int runtime;
  final List<Genre> genres;
  final List<Cast> cast;
  final List<Video> videos;

  MovieDetailsModel({
    required this.id,
    required this.title,
    required this.overview,
    required this.posterPath,
    required this.backdropPath,
    required this.releaseDate,
    required this.voteAverage,
    required this.runtime,
    required this.genres,
    required this.cast,
    required this.videos,
  });

  factory MovieDetailsModel.fromMap(
    Map<String, dynamic> map,
    List<Cast> cast,
    List<Video> videos,
  ) {
    return MovieDetailsModel(
      id: map['id'] ?? 0,
      title: map['title'] ?? '',
      overview: map['overview'] ?? '',
      posterPath: map['poster_path'] ?? '',
      backdropPath: map['backdrop_path'] ?? '',
      releaseDate: map['release_date'] ?? '',
      voteAverage: (map['vote_average'] ?? 0).toDouble(),
      runtime: map['runtime'] ?? 0,
      genres:
          (map['genres'] as List? ?? []).map((x) => Genre.fromMap(x)).toList(),
      cast: cast,
      videos: videos,
    );
  }
}

class Genre {
  final int id;
  final String name;
  Genre({required this.id, required this.name});

  factory Genre.fromMap(Map<String, dynamic> map) {
    return Genre(id: map['id'] ?? 0, name: map['name'] ?? '');
  }
}

class Cast {
  final int id;
  final String name;
  final String profilePath;
  Cast({required this.id, required this.name, required this.profilePath});

  factory Cast.fromMap(Map<String, dynamic> map) {
    return Cast(
      id: map['id'] ?? 0,
      name: map['name'] ?? '',
      profilePath: map['profile_path'] ?? '',
    );
  }
}

class Video {
  final String id;
  final String key;
  final String name;
  final String site;
  final String type;

  Video({
    required this.id,
    required this.key,
    required this.name,
    required this.site,
    required this.type,
  });

  factory Video.fromJson(Map<String, dynamic> json) {
    return Video(
      id: json['id'] ?? '',
      key: json['key'] ?? '',
      name: json['name'] ?? '',
      site: json['site'] ?? '',
      type: json['type'] ?? '',
    );
  }
}
