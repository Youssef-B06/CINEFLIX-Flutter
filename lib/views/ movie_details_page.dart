import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/tmdb_service.dart';

// WIDGET IMAGE REUTILISABLE
class MoviePoster extends StatelessWidget {

  final Movie movie;
  final bool backdrop;

  const MoviePoster({
    super.key,
    required this.movie,
    this.backdrop = false,
  });

  Widget placeholder() {

    return Container(
      color: const Color(0xFF172033),

      child: const Center(
        child: Icon(
          Icons.movie_outlined,
          size: 50,
          color: Colors.white38,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    final url = backdrop ? movie.backdrop : movie.image;

    if (url.isEmpty) return placeholder();

    return Image.network(
      url,
      width: double.infinity,
      fit: BoxFit.cover,

      loadingBuilder: (context, child, progress) {

        if (progress == null) return child;

        return const Center(
          child: CircularProgressIndicator(
            color: Color(0xFFE50914),
          ),
        );
      },

      errorBuilder: (context, error, stackTrace) {
        return placeholder();
      },
    );
  }
}

class MovieDetailsPage extends StatefulWidget {

  final Movie movie;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const MovieDetailsPage({
    super.key,
    required this.movie,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<MovieDetailsPage> createState() =>
      _MovieDetailsPageState();
}

class _MovieDetailsPageState
    extends State<MovieDetailsPage> {

  late Future<Map<String, dynamic>> details;
  late bool favorite;

  @override
  void initState() {
    super.initState();

    favorite = widget.isFavorite;

    details = TmdbService.getMovieDetails(
      widget.movie.id,
    );
  }

  @override
  Widget build(BuildContext context) {

    final movie = widget.movie;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails du film'),

        actions: [
          IconButton(
            icon: Icon(
              favorite
                  ? Icons.favorite
                  : Icons.favorite_border,

              color: const Color(0xFFE50914),
            ),

            onPressed: () {
              widget.onToggleFavorite();

              setState(() {
                favorite = !favorite;
              });
            },
          ),
        ],
      ),

      body: SingleChildScrollView(

        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 650,
            ),

            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.stretch,

              children: [

                // IMAGE DE COUVERTURE
                Stack(
                  alignment: Alignment.bottomCenter,

                  children: [

                    AspectRatio(
                      aspectRatio: 16 / 9,

                      child: MoviePoster(
                        movie: movie,
                        backdrop: true,
                      ),
                    ),

                    Container(
                      height: 100,

                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,

                          colors: [
                            Colors.transparent,
                            Color(0xFF0B1120),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                Padding(
                  padding: const EdgeInsets.all(20),

                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,

                    children: [

                      // TITRE ET AFFICHE
                      Row(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,

                        children: [

                          SizedBox(
                            width: 110,

                            child: ClipRRect(
                              borderRadius:
                              BorderRadius.circular(12),

                              child: AspectRatio(
                                aspectRatio: 2 / 3,
                                child: MoviePoster(movie: movie),
                              ),
                            ),
                          ),

                          const SizedBox(width: 18),

                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,

                              children: [

                                Text(
                                  movie.title,

                                  style: const TextStyle(
                                    fontSize: 27,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 10),

                                Text(
                                  movie.year,
                                  style: const TextStyle(
                                    color: Colors.white54,
                                  ),
                                ),

                                const SizedBox(height: 12),

                                Row(
                                  children: [
                                    const Icon(
                                      Icons.star,
                                      color: Colors.amber,
                                    ),

                                    const SizedBox(width: 6),

                                    Text(
                                      movie.rating
                                          .toStringAsFixed(1)
                                          + '/10',

                                      style: const TextStyle(
                                        fontSize: 19,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),

                                Text(
                                  '${movie.voteCount} votes',
                                  style: const TextStyle(
                                    color: Colors.white54,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 25),

                      // BARRE DE NOTATION
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),

                        child: LinearProgressIndicator(
                          value: (movie.rating / 10)
                              .clamp(0.0, 1.0).toDouble(),

                          minHeight: 8,
                          backgroundColor: Colors.white12,

                          valueColor:
                          const AlwaysStoppedAnimation<Color>(
                            Colors.amber,
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // INFORMATIONS TMDB
                      FutureBuilder<Map<String, dynamic>>(
                        future: details,

                        builder: (context, snapshot) {

                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {

                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }

                          if (snapshot.hasError) {

                            return TextButton(
                              onPressed: () {
                                setState(() {
                                  details = TmdbService
                                      .getMovieDetails(movie.id);
                                });
                              },

                              child: const Text(
                                'Réessayer les informations',
                              ),
                            );
                          }

                          final data = snapshot.data ?? {};
                          final List genres = data['genres'] ?? [];
                          final duration = data['runtime'] ?? 0;

                          return Wrap(
                            spacing: 8,
                            runSpacing: 8,

                            children: [

                              if (duration > 0)

                                Chip(
                                  avatar: const Icon(
                                    Icons.access_time,
                                    size: 18,
                                  ),
                                  label: Text('$duration min'),
                                ),

                              ...genres.map((genre) {
                                return Chip(
                                  label: Text(genre['name'] ?? ''),
                                );
                              }),
                            ],
                          );
                        },
                      ),

                      const SizedBox(height: 25),

                      const Text(
                        'Synopsis',

                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        movie.description.isEmpty
                            ? 'Synopsis non disponible.'
                            : movie.description,

                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                          height: 1.7,
                        ),
                      ),

                      const SizedBox(height: 30),

                      SizedBox(
                        width: double.infinity,

                        child: ElevatedButton.icon(
                          onPressed: () {
                            widget.onToggleFavorite();

                            setState(() {
                              favorite = !favorite;
                            });
                          },

                          icon: Icon(
                            favorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                          ),

                          label: Text(
                            favorite
                                ? 'Retirer des favoris'
                                : 'Ajouter aux favoris',
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      Center(
                        child: TextButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                          },

                          icon: const Icon(Icons.arrow_back),

                          label: const Text(
                            'Retour au catalogue',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}