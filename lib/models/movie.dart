class Movie {


  final int id;
  final String title;
  final String posterPath;
  final String overview;
  final String releaseDate;
  final double voteAverage;

  Movie({
    required this.id,
    required this.title,
    required this.posterPath,
    required this.overview,
    this.releaseDate = '',
    this.voteAverage = 0.0,
  });
  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'],
      title: json['title'],
      posterPath: json['poster_path'] ?? "",
      overview: json['overview'] ?? "",

      releaseDate: json['release_date'] ?? "N/A",
      voteAverage: (json['vote_average'] ?? 0.0).toDouble(),
    );
  }
}