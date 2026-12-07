import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/movie.dart';

class TmdbService {

  static const String token =
  String.fromEnvironment('TMDB_TOKEN');

  static const String baseUrl =
      'https://api.themoviedb.org/3';

  // REQUETE HTTP
  static Future<Map<String, dynamic>> request(
      String path,
      Map<String, String> parameters,
      ) async {

    if (token.isEmpty) {
      throw Exception('Token TMDB manquant');
    }

    final url = Uri.parse('$baseUrl$path')
        .replace(queryParameters: parameters);

    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'accept': 'application/json',
      },
    ).timeout(const Duration(seconds: 20));

    if (response.statusCode == 200) {
      return jsonDecode(response.body)
      as Map<String, dynamic>;
    }

    if (response.statusCode == 401) {
      throw Exception('Token TMDB invalide');
    }

    if (response.statusCode == 429) {
      throw Exception(
        'Trop de requêtes. Réessayez plus tard.',
      );
    }

    throw Exception(
      'Erreur TMDB : ${response.statusCode}',
    );
  }

  // CATALOGUE
  static Future<Map<String, dynamic>> getMovies({
    int page = 1,
    String query = '',
    int? genreId,
    bool topRated = false,
  }) {

    if (query.trim().isNotEmpty) {
      return request('/search/movie', {
        'language': 'fr-FR',
        'query': query.trim(),
        'include_adult': 'false',
        'page': page.toString(),
      });
    }

    if (topRated) {
      return request('/movie/top_rated', {
        'language': 'fr-FR',
        'page': page.toString(),
      });
    }

    return request('/discover/movie', {
      'language': 'fr-FR',
      'sort_by': 'popularity.desc',
      'include_adult': 'false',
      'include_video': 'false',
      'page': page.toString(),

      if (genreId != null)
        'with_genres': genreId.toString(),
    });
  }

  // FILMS LES MIEUX NOTES
  static Future<List<Movie>> getTopRated() async {

    final data = await request('/movie/top_rated', {
      'language': 'fr-FR',
      'page': '1',
    });

    final List results = data['results'] ?? [];

    return results.map((json) {
      return Movie.fromJson(
        Map<String, dynamic>.from(json),
      );
    }).toList();
  }

  // TOUS LES GENRES TMDB
  static Future<List<MovieGenre>> getGenres() async {

    final data = await request('/genre/movie/list', {
      'language': 'fr-FR',
    });

    final List genres = data['genres'] ?? [];

    return genres.map((json) {
      return MovieGenre.fromJson(
        Map<String, dynamic>.from(json),
      );
    }).toList();
  }

  // DETAILS D'UN FILM
  static Future<Map<String, dynamic>> getMovieDetails(
      int id,
      ) {
    return request('/movie/$id', {
      'language': 'fr-FR',
    });
  }
}