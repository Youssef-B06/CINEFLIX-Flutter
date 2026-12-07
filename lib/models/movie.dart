class Movie {
  final int id;
  final String title;
  final String description;
  final String posterPath;
  final String backdropPath;
  final String year;
  final double rating;
  final int voteCount;
  final List<int> genreIds;

  const Movie({
    required this.id,
    required this.title,
    required this.description,
    required this.posterPath,
    required this.backdropPath,
    required this.year,
    required this.rating,
    required this.voteCount,
    required this.genreIds,
  });

  String get image {
    if (posterPath.isEmpty) return '';

    return 'https://image.tmdb.org/t/p/w500$posterPath';
  }

  String get backdrop {
    if (backdropPath.isEmpty) return image;

    return 'https://image.tmdb.org/t/p/w780$backdropPath';
  }

  factory Movie.fromJson(Map<String, dynamic> json) {
    final String date = json['release_date'] ?? '';

    return Movie(
      id: json['id'],
      title: json['title'] ?? 'Sans titre',
      description: json['overview'] ?? '',
      posterPath: json['poster_path'] ?? '',
      backdropPath: json['backdrop_path'] ?? '',

      year: date.length >= 4
          ? date.substring(0, 4)
          : 'N/A',

      rating: (json['vote_average'] as num? ?? 0)
          .toDouble(),

      voteCount: json['vote_count'] ?? 0,

      genreIds: List<int>.from(
        json['genre_ids'] ?? [],
      ),
    );
  }
}

class MovieGenre {
  final int id;
  final String name;

  const MovieGenre({
    required this.id,
    required this.name,
  });

  factory MovieGenre.fromJson(Map<String, dynamic> json) {
    return MovieGenre(
      id: json['id'],
      name: json['name'],
    );
  }
}