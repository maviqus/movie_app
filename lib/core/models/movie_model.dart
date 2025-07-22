// ignore_for_file: public_member_api_docs, sort_constructors_first
class MovieModel {
  String title;
  int id;
  String posterPath;
  double voteAverage;

  MovieModel({
    required this.title,
    required this.id,
    required this.posterPath,
    required this.voteAverage,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'title': title,
      'id': id,
      'poster_path': posterPath,
      'vote_average': voteAverage,
    };
  }

  factory MovieModel.fromMap(Map<String, dynamic> map) {
    // Defensive: handle null, int, double, String, or missing vote_average
    double parseVoteAverage(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) {
        final parsed = double.tryParse(value);
        return parsed ?? 0.0;
      }
      return 0.0;
    }

    return MovieModel(
      title: map['title'] ?? '',
      id: map['id'] is int ? map['id'] : int.tryParse('${map['id']}') ?? 0,
      posterPath: map['poster_path'] ?? '',
      voteAverage: parseVoteAverage(map['vote_average']),
    );
  }
}
