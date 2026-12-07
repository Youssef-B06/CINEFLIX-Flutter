import 'dart:async';
import 'dart:math';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/tmdb_service.dart';

const red = Color(0xFFE50914);
const dark = Color(0xFF0B1120);
const cardColor = Color(0xFF172033);

// DEFILEMENT AVEC SOURIS ET ECRAN TACTILE

class CinemaScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.stylus,
    PointerDeviceKind.trackpad,
  };
}

// PAGE PRINCIPALE

class MoviesPage extends StatefulWidget {
  const MoviesPage({super.key});

  @override
  State<MoviesPage> createState() => _MoviesPageState();
}

class _MoviesPageState extends State<MoviesPage> {
  final searchController = TextEditingController();

  final PageController featuredController =
  PageController(keepPage: false);

  final Random random = Random();

  Timer? featuredTimer;

  final List<Movie> movies = [];

  final Map<int, Movie> favorites = {};

  final Map<int, Future<Map<String, dynamic>>>
  detailsCache = {};

  late Future<List<MovieGenre>> genresFuture;
  late Future<List<Movie>> topRatedFuture;

  Movie? selectedMovie;

  int featuredIndex = 0;
  int navigationIndex = 0;
  int currentPage = 0;
  int totalPages = 1;

  int? selectedGenre;

  bool isLoading = false;
  bool showTopRated = false;
  bool pauseCarousel = false;

  String query = '';
  String errorMessage = '';

  bool get defaultCatalogue =>
      query.isEmpty &&
          selectedGenre == null &&
          !showTopRated;

  List<Movie> get featuredMovies =>
      movies.take(6).toList();

  @override
  void initState() {
    super.initState();

    genresFuture = TmdbService.getGenres();

    topRatedFuture = TmdbService.getTopRated();

    loadMovies();

    startCarousel();
  }

  @override
  void dispose() {
    featuredTimer?.cancel();
    featuredController.dispose();
    searchController.dispose();

    super.dispose();
  }

  // CARROUSEL AUTOMATIQUE

  void startCarousel() {
    featuredTimer = Timer.periodic(
      const Duration(seconds: 7),
          (_) {
        if (!mounted ||
            pauseCarousel ||
            isLoading ||
            navigationIndex != 0 ||
            !defaultCatalogue ||
            !featuredController.hasClients ||
            featuredMovies.length < 2 ||
            ModalRoute.of(context)?.isCurrent == false) {
          return;
        }

        moveFeatured(1);
      },
    );
  }

  // CHANGER LE FILM A LA UNE

  void moveFeatured(int direction) {
    final count = featuredMovies.length;

    if (count < 2 ||
        !featuredController.hasClients) {
      return;
    }

    final nextIndex =
        (featuredIndex + direction + count) % count;

    featuredController.animateToPage(
      nextIndex,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  // CHARGEMENT TMDB

  Future<void> loadMovies({
    bool reset = false,
  }) async {
    if (isLoading) return;

    if (!reset && currentPage >= totalPages) {
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = '';

      if (reset) {
        movies.clear();

        selectedMovie = null;
        currentPage = 0;
        totalPages = 1;
        featuredIndex = 0;
      }
    });

    try {
      final data = await TmdbService.getMovies(
        page: currentPage + 1,
        query: query,
        genreId: selectedGenre,
        topRated: showTopRated,
      );

      final List results = data['results'] ?? [];

      final newMovies = results.map((json) {
        return Movie.fromJson(
          Map<String, dynamic>.from(json),
        );
      }).toList();

      if (!mounted) return;

      setState(() {
        for (final movie in newMovies) {
          if (!movies.any((m) => m.id == movie.id)) {
            movies.add(movie);
          }
        }

        currentPage++;

        totalPages =
            (data['total_pages'] as int? ?? 1)
                .clamp(0, 500)
                .toInt();

        if (movies.isNotEmpty) {
          selectedMovie ??= movies.first;
        }
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        errorMessage = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // RECHERCHE

  void searchMovies() {
    if (isLoading) return;

    FocusScope.of(context).unfocus();

    setState(() {
      query = searchController.text.trim();
      selectedGenre = null;
      showTopRated = false;
    });

    loadMovies(reset: true);
  }

  // FILTRAGE PAR GENRE

  void selectGenre(int? genreId) {
    if (isLoading) return;

    searchController.clear();

    setState(() {
      query = '';
      selectedGenre = genreId;
      showTopRated = false;
    });

    loadMovies(reset: true);
  }

  // FILMS LES MIEUX NOTES

  void selectTopRated() {
    if (isLoading) return;

    searchController.clear();

    setState(() {
      query = '';
      selectedGenre = null;
      showTopRated = true;
    });

    loadMovies(reset: true);
  }

  // FAVORIS

  void toggleFavorite(Movie movie) {
    if (!mounted) return;

    setState(() {
      if (favorites.containsKey(movie.id)) {
        favorites.remove(movie.id);
      } else {
        favorites[movie.id] = movie;
      }
    });
  }

  // FILM ALEATOIRE

  void randomMovie() {
    if (movies.length < 2) return;

    final otherMovies = movies.where(
          (movie) => movie.id != selectedMovie?.id,
    ).toList();

    setState(() {
      selectedMovie = otherMovies[
      random.nextInt(otherMovies.length)
      ];
    });
  }

  // OUVRIR LES DETAILS

  void openMovie(Movie movie) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _MovieDetailsPage(
          movie: movie,

          isFavorite:
          favorites.containsKey(movie.id),

          onToggleFavorite: () {
            toggleFavorite(movie);
          },
        ),
      ),
    );
  }

  // NOTE DU FILM

  Widget ratingBadge(Movie movie) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),

      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(9),
      ),

      child: Row(
        mainAxisSize: MainAxisSize.min,

        children: [
          const Icon(
            Icons.star_rounded,
            color: Colors.amber,
            size: 17,
          ),

          const SizedBox(width: 5),

          Text(
            movie.rating.toStringAsFixed(1),

            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // BOUTON FAVORI

  Widget favoriteButton(Movie movie) {
    final favorite =
    favorites.containsKey(movie.id);

    return IconButton(
      tooltip: favorite
          ? 'Retirer des favoris'
          : 'Ajouter aux favoris',

      onPressed: () => toggleFavorite(movie),

      style: IconButton.styleFrom(
        backgroundColor: Colors.black87,
        minimumSize: const Size(38, 38),
      ),

      icon: Icon(
        favorite
            ? Icons.favorite
            : Icons.favorite_border,

        color: favorite ? red : Colors.white,
        size: 19,
      ),
    );
  }

  // TITRE DES SECTIONS

  Widget sectionTitle(
      String title, {
        String? subtitle,
        IconData? icon,
        VoidCallback? onSeeAll,
      }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        20, 18, 20, 12,
      ),

      child: Row(
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              color: Colors.amber,
              size: 26,
            ),

            const SizedBox(width: 10),
          ],

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [
                Text(
                  title,

                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                if (subtitle != null) ...[
                  const SizedBox(height: 5),

                  Text(
                    subtitle,

                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 13,
                    ),
                  ),
                ],
              ],
            ),
          ),

          if (onSeeAll != null)
            TextButton(
              onPressed: onSeeAll,

              child: const Text(
                'Voir tout →',

                style: TextStyle(
                  color: Color(0xFFFF6B73),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // BARRE DE RECHERCHE

  Widget searchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        20, 18, 20, 12,
      ),

      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 850,
          ),

          child: TextField(
            controller: searchController,
            enabled: !isLoading,

            textInputAction: TextInputAction.search,

            onSubmitted: (_) => searchMovies(),

            onChanged: (_) {
              setState(() {});
            },

            decoration: InputDecoration(
              hintText: 'Rechercher un film, un titre...',

              filled: true,
              fillColor: cardColor,

              contentPadding:
              const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 18,
              ),

              prefixIcon: const Icon(
                Icons.search_rounded,
                color: red,
              ),

              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,

                children: [
                  if (searchController.text.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.close),

                      onPressed: isLoading
                          ? null
                          : () {
                        searchController.clear();
                        searchMovies();
                      },
                    ),

                  IconButton(
                    icon: const Icon(
                      Icons.arrow_forward_rounded,
                      color: red,
                    ),

                    onPressed:
                    isLoading ? null : searchMovies,
                  ),
                ],
              ),

              enabledBorder: OutlineInputBorder(
                borderRadius:
                BorderRadius.circular(18),

                borderSide: const BorderSide(
                  color: Colors.white12,
                ),
              ),

              focusedBorder: OutlineInputBorder(
                borderRadius:
                BorderRadius.circular(18),

                borderSide: const BorderSide(
                  color: red,
                  width: 2,
                ),
              ),

              border: OutlineInputBorder(
                borderRadius:
                BorderRadius.circular(18),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // BOUTON CATEGORIE

  Widget categoryChip(
      String name,
      bool selected,
      VoidCallback action,
      ) {
    return Padding(
      padding: const EdgeInsets.only(right: 9),

      child: ChoiceChip(
        label: Text(name),
        selected: selected,

        showCheckmark: false,

        selectedColor: red,
        backgroundColor: cardColor,

        padding: const EdgeInsets.symmetric(
          horizontal: 9,
          vertical: 8,
        ),

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),

        side: BorderSide(
          color: selected ? red : Colors.white12,
        ),

        labelStyle: TextStyle(
          color: Colors.white,

          fontWeight: selected
              ? FontWeight.bold
              : FontWeight.normal,
        ),

        onSelected: isLoading
            ? null
            : (_) => action(),
      ),
    );
  }

  // TOUS LES GENRES TMDB

  Widget genresBar() {
    return FutureBuilder<List<MovieGenre>>(
      future: genresFuture,

      builder: (context, snapshot) {
        final genres = snapshot.data ?? [];

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,

          padding: const EdgeInsets.symmetric(
            horizontal: 20,
          ),

          child: Row(
            children: [
              categoryChip(
                'Tous',
                defaultCatalogue,
                    () => selectGenre(null),
              ),

              categoryChip(
                '★ Mieux notés',
                showTopRated,
                selectTopRated,
              ),

              ...genres.map((genre) {
                return categoryChip(
                  genre.name,

                  selectedGenre == genre.id,

                      () => selectGenre(genre.id),
                );
              }),

              if (snapshot.connectionState ==
                  ConnectionState.waiting)
                const Padding(
                  padding: EdgeInsets.all(10),

                  child: SizedBox(
                    width: 20,
                    height: 20,

                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  ),
                ),

              if (snapshot.hasError)
                TextButton(
                  onPressed: () {
                    setState(() {
                      genresFuture =
                          TmdbService.getGenres();
                    });
                  },

                  child: const Text(
                    'Réessayer les genres',
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  // BOUTON FLECHE DU CARROUSEL

  Widget carouselArrow(
      IconData icon,
      VoidCallback action,
      ) {
    return Material(
      color: Colors.black54,
      shape: const CircleBorder(),

      child: IconButton(
        onPressed: action,

        icon: Icon(
          icon,
          color: Colors.white,
          size: 28,
        ),
      ),
    );
  }

  // CARROUSEL A LA UNE

  Widget featuredSection() {
    final list = featuredMovies;

    if (list.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        sectionTitle(
          'À la une',

          subtitle:
          'Notre sélection cinématographique du moment',
        ),

        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
          ),

          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 1250,
              ),

              child: LayoutBuilder(
                builder: (context, constraints) {
                  final desktop =
                      constraints.maxWidth > 700;

                  return MouseRegion(
                    onEnter: (_) {
                      pauseCarousel = true;
                    },

                    onExit: (_) {
                      pauseCarousel = false;
                    },

                    child: SizedBox(
                      height: desktop ? 350 : 320,

                      child: Stack(
                        alignment: Alignment.center,

                        children: [
                          // PAGEVIEW

                          PageView.builder(
                            controller:
                            featuredController,

                            itemCount: list.length,

                            onPageChanged: (index) {
                              setState(() {
                                featuredIndex = index;
                              });
                            },

                            itemBuilder:
                                (context, index) {
                              return featuredCard(
                                list[index],
                                desktop,
                              );
                            },
                          ),

                          // FLECHE GAUCHE

                          if (list.length > 1)
                            Positioned(
                              left: 8,

                              child: carouselArrow(
                                Icons.chevron_left,

                                    () => moveFeatured(-1),
                              ),
                            ),

                          // FLECHE DROITE

                          if (list.length > 1)
                            Positioned(
                              right: 8,

                              child: carouselArrow(
                                Icons.chevron_right,

                                    () => moveFeatured(1),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),

        const SizedBox(height: 16),

        // INDICATEURS DU CARROUSEL

        Row(
          mainAxisAlignment:
          MainAxisAlignment.center,

          children: List.generate(
            list.length,

                (index) {
              return GestureDetector(
                onTap: () {
                  if (!featuredController.hasClients) {
                    return;
                  }

                  featuredController.animateToPage(
                    index,

                    duration: const Duration(
                      milliseconds: 450,
                    ),

                    curve: Curves.easeInOut,
                  );
                },

                child: AnimatedContainer(
                  duration: const Duration(
                    milliseconds: 300,
                  ),

                  margin: const EdgeInsets.symmetric(
                    horizontal: 4,
                  ),

                  width:
                  featuredIndex == index ? 28 : 8,

                  height: 8,

                  decoration: BoxDecoration(
                    color: featuredIndex == index
                        ? red
                        : Colors.white24,

                    borderRadius:
                    BorderRadius.circular(20),
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 15),

        Center(
          child: TextButton.icon(
            onPressed: () {
              setState(() {
                if (featuredTimer?.isActive ?? false) {
                  featuredTimer?.cancel();
                } else {
                  startCarousel();
                }
              });
            },

            icon: Icon(
              (featuredTimer?.isActive ?? false)
                  ? Icons.pause_circle_outline
                  : Icons.play_circle_outline,
              size: 19,
            ),

            label: Text(
              (featuredTimer?.isActive ?? false)
                  ? 'Pause du défilement'
                  : 'Reprendre le défilement',
            ),
          ),
        ),
      ],
    );
  }

  // DESIGN D'UN FILM A LA UNE

  Widget featuredCard(
      Movie movie,
      bool desktop,
      ) {
    return Container(
      clipBehavior: Clip.antiAlias,

      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(23),
      ),

      child: Stack(
        children: [
          // IMAGE DE FOND

          Positioned.fill(
            child: _MoviePoster(
              movie: movie,
              backdrop: true,
            ),
          ),

          // DEGRADE CINEMATOGRAPHIQUE

          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: desktop
                      ? Alignment.centerLeft
                      : Alignment.topCenter,

                  end: desktop
                      ? Alignment.centerRight
                      : Alignment.bottomCenter,

                  colors: desktop
                      ? const [
                    Color(0xFA0B1120),
                    Color(0xB50B1120),
                    Color(0x100B1120),
                  ]
                      : const [
                    Colors.transparent,
                    Color(0x770B1120),
                    Color(0xFF0B1120),
                  ],
                ),
              ),
            ),
          ),

          // FAVORI

          Positioned(
            top: 12,
            right: 15,

            child: favoriteButton(movie),
          ),

          // INFORMATIONS

          Positioned(
            left: desktop ? 65 : 45,
            right: desktop ? 65 : 45,
            bottom: 24,

            child: Align(
              alignment: Alignment.centerLeft,

              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 480,
                ),

                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [
                    Container(
                      padding:
                      const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),

                      decoration: BoxDecoration(
                        color: red,

                        borderRadius:
                        BorderRadius.circular(7),
                      ),

                      child: const Text(
                        'SÉLECTION CINEFLIX',

                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      movie.title,
                      maxLines: 2,

                      overflow:
                      TextOverflow.ellipsis,

                      style: TextStyle(
                        color: Colors.white,

                        fontSize: desktop ? 35 : 23,

                        fontWeight: FontWeight.w900,
                        height: 1.15,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Wrap(
                      spacing: 12,
                      runSpacing: 6,

                      crossAxisAlignment:
                      WrapCrossAlignment.center,

                      children: [
                        ratingBadge(movie),

                        Text(
                          movie.year,

                          style: const TextStyle(
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Text(
                      movie.description.isEmpty
                          ? 'Découvrez ce film.'
                          : movie.description,

                      maxLines: 2,

                      overflow:
                      TextOverflow.ellipsis,

                      style: const TextStyle(
                        color: Colors.white70,
                        height: 1.5,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 15),

                    ElevatedButton.icon(
                      onPressed: () {
                        openMovie(movie);
                      },

                      icon: const Icon(
                        Icons.info_outline,
                      ),

                      label: const Text(
                        'Voir les détails',
                      ),

                      style: ElevatedButton.styleFrom(
                        backgroundColor: red,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(100, 45),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // CARTE PROFESSIONNELLE

  Widget movieCard(Movie movie) {
    return Card(
      color: cardColor,
      margin: EdgeInsets.zero,
      elevation: 0,

      clipBehavior: Clip.antiAlias,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),

        side: const BorderSide(
          color: Colors.white10,
        ),
      ),

      child: InkWell(
        onTap: () => openMovie(movie),

        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.stretch,

          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,

                children: [
                  _MoviePoster(movie: movie),

                  Positioned(
                    top: 7,
                    left: 6,

                    child: ratingBadge(movie),
                  ),

                  Positioned(
                    top: 3,
                    right: 3,

                    child: favoriteButton(movie),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(10),

              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [
                  Text(
                    movie.title,
                    maxLines: 2,

                    overflow:
                    TextOverflow.ellipsis,

                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      height: 1.3,
                    ),
                  ),

                  const SizedBox(height: 7),

                  Text(
                    movie.year,

                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Voir les détails →',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,

                    style: TextStyle(
                      color: Color(0xFFFF6B73),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // LES MIEUX NOTES

  Widget topRatedSection() {
    return FutureBuilder<List<Movie>>(
      future: topRatedFuture,

      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(25),

            child: Center(
              child: CircularProgressIndicator(
                color: red,
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return TextButton(
            onPressed: () {
              setState(() {
                topRatedFuture =
                    TmdbService.getTopRated();
              });
            },

            child: const Text(
              'Réessayer les mieux notés',
            ),
          );
        }

        final list = snapshot.data ?? [];

        if (list.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,

          children: [
            sectionTitle(
              'Les mieux notés',

              icon: Icons.emoji_events_outlined,

              subtitle:
              'Les films préférés des spectateurs',

              onSeeAll:
              isLoading ? null : selectTopRated,
            ),

            SizedBox(
              height: 295,

              child: ListView.builder(
                scrollDirection: Axis.horizontal,

                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                ),

                itemCount: list.length,

                itemBuilder: (context, index) {
                  return Container(
                    width: 155,

                    margin: const EdgeInsets.only(
                      right: 14,
                    ),

                    child: movieCard(list[index]),
                  );
                },
              ),
            ),

            const SizedBox(height: 15),
          ],
        );
      },
    );
  }

  // EXERCICE 2 : GRIDVIEW BUILDER

  Widget moviesGrid(
      List<Movie> list, {
        bool primary = false,
      }) {
    return GridView.builder(
      primary: primary,

      padding: const EdgeInsets.fromLTRB(
        20, 10, 20, 20,
      ),

      itemCount: list.length,

      gridDelegate:
      const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 210,
        crossAxisSpacing: 14,
        mainAxisSpacing: 18,
        mainAxisExtent: 310,
      ),

      itemBuilder: (context, index) {
        return movieCard(list[index]);
      },
    );
  }

  // CHARGER PLUS DE FILMS

  Widget loadMoreButton() {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.all(12),

        child: SizedBox(
          width: 25,
          height: 25,

          child: CircularProgressIndicator(
            color: red,
            strokeWidth: 3,
          ),
        ),
      );
    }

    if (currentPage >= totalPages) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.all(10),

      child: ElevatedButton.icon(
        onPressed: () => loadMovies(),

        icon: Icon(
          errorMessage.isEmpty
              ? Icons.add
              : Icons.refresh,
        ),

        label: Text(
          errorMessage.isEmpty
              ? 'Charger plus de films'
              : 'Réessayer',
        ),

        style: ElevatedButton.styleFrom(
          backgroundColor: red,
          foregroundColor: Colors.white,
        ),
      ),
    );
  }

  // CATALOGUE PRINCIPAL

  Widget cataloguePage() {
    String heading = 'Films populaires';

    if (query.isNotEmpty) {
      heading = 'Résultats de recherche';
    } else if (showTopRated) {
      heading = 'Films les mieux notés';
    } else if (selectedGenre != null) {
      heading = 'Films de la catégorie';
    }

    return Column(
      children: [
        Expanded(
          child: NestedScrollView(
            headerSliverBuilder:
                (context, innerScrolled) {
              return [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,

                    children: [
                      searchBar(),

                      genresBar(),

                      if (defaultCatalogue &&
                          movies.isNotEmpty)
                        featuredSection(),

                      Offstage(
                        offstage: !defaultCatalogue,

                        child: topRatedSection(),
                      ),

                      sectionTitle(
                        heading,

                        subtitle:
                        '${movies.length} films chargés',
                      ),

                      if (errorMessage.isNotEmpty)
                        Padding(
                          padding:
                          const EdgeInsets.all(20),

                          child: Text(
                            errorMessage,

                            style: const TextStyle(
                              color: Colors.redAccent,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ];
            },

            body: movies.isEmpty
                ? ListView(
              children: [
                Padding(
                  padding:
                  const EdgeInsets.all(40),

                  child: Center(
                    child: Text(
                      isLoading
                          ? 'Chargement du catalogue...'
                          : 'Aucun film trouvé',
                    ),
                  ),
                ),
              ],
            )
                : moviesGrid(
              movies,
              primary: true,
            ),
          ),
        ),

        if (MediaQuery.of(context)
            .viewInsets.bottom ==
            0)
          loadMoreButton(),
      ],
    );
  }

  // PAGE DECOUVRIR

  Widget singleMoviePage() {
    if (selectedMovie == null) {
      return const Center(
        child: Text(
          'Chargez des films depuis le catalogue.',
          textAlign: TextAlign.center,
        ),
      );
    }

    final movie = selectedMovie!;

    return SingleChildScrollView(
      primary: false,

      padding: const EdgeInsets.all(20),

      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 850,
          ),

          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.stretch,

            children: [
              const Text(
                'DÉCOUVREZ LE CINÉMA',

                style: TextStyle(
                  color: Color(0xFFFF6B73),
                  fontSize: 12,
                  letterSpacing: 3,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'Votre prochaine découverte',

                style: TextStyle(
                  fontSize: 29,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'Explorez et découvrez des films exceptionnels.',

                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 15,
                ),
              ),

              const SizedBox(height: 22),

              // EXERCICE 1 : DROPDOWNBUTTON

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 6,
                ),

                decoration: BoxDecoration(
                  color: cardColor,

                  borderRadius:
                  BorderRadius.circular(14),

                  border: Border.all(
                    color: Colors.white24,
                  ),
                ),

                child: Row(
                  children: [
                    const Icon(
                      Icons.movie_creation_outlined,
                      color: red,
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<Movie>(
                          value: selectedMovie,
                          isExpanded: true,
                          dropdownColor: cardColor,

                          items: movies.map((film) {
                            return DropdownMenuItem<Movie>(
                              value: film,

                              child: Text(
                                film.title,

                                overflow:
                                TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),

                          onChanged: (value) {
                            if (value == null) return;

                            setState(() {
                              selectedMovie = value;
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              Container(
                clipBehavior: Clip.antiAlias,

                decoration: BoxDecoration(
                  color: cardColor,

                  borderRadius:
                  BorderRadius.circular(22),

                  border: Border.all(
                    color: Colors.white12,
                  ),
                ),

                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.stretch,

                  children: [
                    Stack(
                      children: [
                        AspectRatio(
                          aspectRatio: 16 / 9,

                          child: _MoviePoster(
                            movie: movie,
                            backdrop: true,
                          ),
                        ),

                        Positioned(
                          right: 12,
                          top: 12,

                          child: favoriteButton(movie),
                        ),

                        Positioned(
                          bottom: 12,
                          left: 12,

                          child: ratingBadge(movie),
                        ),
                      ],
                    ),

                    Padding(
                      padding: const EdgeInsets.all(20),

                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,

                        children: [
                          _MovieSummary(movie: movie),

                          const SizedBox(height: 20),

                          if (navigationIndex == 1)
                            _MovieInformation(
                              key: ValueKey(movie.id),

                              details:
                              detailsCache.putIfAbsent(
                                movie.id,

                                    () => TmdbService
                                    .getMovieDetails(movie.id),
                              ),

                              onRetry: () {
                                setState(() {
                                  detailsCache.remove(
                                    movie.id,
                                  );
                                });
                              },
                            ),

                          const SizedBox(height: 20),

                          const Divider(
                            color: Colors.white12,
                          ),

                          const SizedBox(height: 15),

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
                              fontSize: 15,
                              height: 1.8,
                            ),
                          ),

                          const SizedBox(height: 25),

                          Wrap(
                            spacing: 12,
                            runSpacing: 10,

                            children: [
                              ElevatedButton.icon(
                                onPressed: () {
                                  openMovie(movie);
                                },

                                icon: const Icon(
                                  Icons.info_outline,
                                ),

                                label: const Text(
                                  'Voir les détails',
                                ),
                              ),

                              favoriteButton(movie),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              OutlinedButton.icon(
                onPressed:
                movies.length < 2 ? null : randomMovie,

                icon: const Icon(
                  Icons.shuffle_rounded,
                  color: red,
                ),

                label: const Text(
                  'Découvrir un autre film',

                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                  ),
                ),

                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(100, 55),

                  side: const BorderSide(
                    color: Colors.white24,
                  ),
                ),
              ),

              const SizedBox(height: 25),

              const Center(
                child: Text(
                  'Chaque film est une nouvelle aventure.',

                  textAlign: TextAlign.center,

                  style: TextStyle(
                    color: Colors.white38,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // PAGE FAVORIS

  Widget favoritesPage() {
    if (favorites.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,

          children: [
            Icon(
              Icons.favorite_border,
              color: Colors.white24,
              size: 85,
            ),

            SizedBox(height: 20),

            Text(
              'Votre collection vous attend',

              textAlign: TextAlign.center,

              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 10),

            Text(
              'Ajoutez vos films préférés aux favoris.',

              textAlign: TextAlign.center,

              style: TextStyle(
                color: Colors.white54,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,

      children: [
        sectionTitle(
          'Ma collection',

          subtitle:
          '${favorites.length} films dans vos favoris',
        ),

        Expanded(
          child: moviesGrid(
            favorites.values.toList(),
          ),
        ),
      ],
    );
  }

  // INTERFACE PRINCIPALE

  @override
  Widget build(BuildContext context) {
    final keyboardVisible =
        MediaQuery.of(context).viewInsets.bottom > 0;

    return ScrollConfiguration(
      behavior: CinemaScrollBehavior(),

      child: Container(
        color: dark,

        child: Column(
          children: [
            Expanded(
              child: IndexedStack(
                index: navigationIndex,

                children: [
                  cataloguePage(),
                  singleMoviePage(),
                  favoritesPage(),
                ],
              ),
            ),

            if (!keyboardVisible)
              const Padding(
                padding: EdgeInsets.all(7),

                child: Text(
                  'This product uses the TMDB API but is '
                      'not endorsed or certified by TMDB.',

                  textAlign: TextAlign.center,

                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 10,
                  ),
                ),
              ),

            // BARRE DE NAVIGATION

            if (!keyboardVisible)
              NavigationBar(
                height: 70,

                backgroundColor:
                const Color(0xFF111827),

                indicatorColor:
                const Color(0xFF641220),

                selectedIndex: navigationIndex,

                onDestinationSelected: (index) {
                  setState(() {
                    navigationIndex = index;
                  });
                },

                destinations: const [
                  NavigationDestination(
                    icon: Icon(
                      Icons.grid_view_outlined,
                    ),

                    selectedIcon: Icon(
                      Icons.grid_view_rounded,
                      color: red,
                    ),

                    label: 'Catalogue',
                  ),

                  NavigationDestination(
                    icon: Icon(
                      Icons.explore_outlined,
                    ),

                    selectedIcon: Icon(
                      Icons.explore,
                      color: red,
                    ),

                    label: 'Découvrir',
                  ),

                  NavigationDestination(
                    icon: Icon(
                      Icons.favorite_border,
                    ),

                    selectedIcon: Icon(
                      Icons.favorite,
                      color: red,
                    ),

                    label: 'Favoris',
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

// WIDGET IMAGE DU FILM

class _MoviePoster extends StatelessWidget {
  final Movie movie;
  final bool backdrop;

  const _MoviePoster({
    required this.movie,
    this.backdrop = false,
  });

  Widget placeholder() {
    return Container(
      color: cardColor,

      child: const Center(
        child: Icon(
          Icons.movie_outlined,
          color: Colors.white38,
          size: 50,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final url = backdrop
        ? movie.backdrop
        : movie.image;

    if (url.isEmpty) {
      return placeholder();
    }

    return Image.network(
      url,
      width: double.infinity,

      fit: BoxFit.cover,

      alignment: Alignment.center,

      loadingBuilder: (context, child, progress) {
        if (progress == null) {
          return child;
        }

        return const Center(
          child: CircularProgressIndicator(
            color: red,
            strokeWidth: 2,
          ),
        );
      },

      errorBuilder: (context, error, stackTrace) {
        return placeholder();
      },
    );
  }
}

// BARRE DE NOTATION

class _RatingBar extends StatelessWidget {
  final double rating;

  const _RatingBar({
    required this.rating,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),

      child: LinearProgressIndicator(
        value: (rating / 10)
            .clamp(0.0, 1.0)
            .toDouble(),

        minHeight: 8,

        backgroundColor: Colors.white12,

        valueColor:
        const AlwaysStoppedAnimation<Color>(
          Colors.amber,
        ),
      ),
    );
  }
}

// RESUME ET NOTE DU FILM

class _MovieSummary extends StatelessWidget {
  final Movie movie;

  const _MovieSummary({
    required this.movie,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment:
      CrossAxisAlignment.start,

      children: [
        SizedBox(
          width: 105,

          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),

            child: AspectRatio(
              aspectRatio: 2 / 3,

              child: _MoviePoster(movie: movie),
            ),
          ),
        ),

        const SizedBox(width: 17),

        Expanded(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,

            children: [
              Text(
                movie.title,

                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                'Sortie : ${movie.year}',

                style: const TextStyle(
                  color: Colors.white54,
                ),
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  const Icon(
                    Icons.star_rounded,
                    color: Colors.amber,
                    size: 26,
                  ),

                  const SizedBox(width: 6),

                  Flexible(
                    child: Text(
                      '${movie.rating.toStringAsFixed(1)}/10',

                      style: const TextStyle(
                        color: Colors.amber,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              _RatingBar(
                rating: movie.rating,
              ),

              const SizedBox(height: 8),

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
    );
  }
}

// GENRES ET DUREE DU FILM

class _MovieInformation extends StatelessWidget {
  final Future<Map<String, dynamic>> details;

  final VoidCallback onRetry;

  const _MovieInformation({
    super.key,
    required this.details,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: details,

      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: red,
            ),
          );
        }

        if (snapshot.hasError) {
          return TextButton.icon(
            onPressed: onRetry,

            icon: const Icon(Icons.refresh),

            label: const Text(
              'Réessayer les informations',
            ),
          );
        }

        final data = snapshot.data ?? {};

        final List genres = data['genres'] ?? [];

        final int duration =
            data['runtime'] as int? ?? 0;

        final hours = duration ~/ 60;

        final minutes = duration % 60;

        return Wrap(
          spacing: 8,
          runSpacing: 8,

          children: [
            if (duration > 0)
              Chip(
                backgroundColor:
                const Color(0xFF303B50),

                avatar: const Icon(
                  Icons.access_time,
                  size: 17,
                ),

                label: Text(
                  '${hours}h ${minutes}min',
                ),
              ),

            ...genres.map((genre) {
              return Chip(
                backgroundColor:
                const Color(0xFF303B50),

                label: Text(
                  genre['name'] ?? '',
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

// PAGE DETAILS

class _MovieDetailsPage extends StatefulWidget {
  final Movie movie;

  final bool isFavorite;

  final VoidCallback onToggleFavorite;

  const _MovieDetailsPage({
    required this.movie,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<_MovieDetailsPage> createState() =>
      _MovieDetailsPageState();
}

class _MovieDetailsPageState
    extends State<_MovieDetailsPage> {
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

  void toggleFavorite() {
    widget.onToggleFavorite();

    setState(() {
      favorite = !favorite;
    });
  }

  @override
  Widget build(BuildContext context) {
    final movie = widget.movie;

    return Scaffold(
      backgroundColor: dark,

      appBar: AppBar(
        title: const Text('Détails du film'),

        actions: [
          IconButton(
            onPressed: toggleFavorite,

            icon: Icon(
              favorite
                  ? Icons.favorite
                  : Icons.favorite_border,

              color: red,
            ),
          ),
        ],
      ),

      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 850,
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

                      child: _MoviePoster(
                        movie: movie,
                        backdrop: true,
                      ),
                    ),

                    Container(
                      height: 110,

                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,

                          colors: [
                            Colors.transparent,
                            dark,
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                Padding(
                  padding: const EdgeInsets.all(24),

                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,

                    children: [
                      _MovieSummary(movie: movie),

                      const SizedBox(height: 25),

                      _MovieInformation(
                        details: details,

                        onRetry: () {
                          setState(() {
                            details = TmdbService
                                .getMovieDetails(movie.id);
                          });
                        },
                      ),

                      const SizedBox(height: 25),

                      const Divider(
                        color: Colors.white12,
                      ),

                      const SizedBox(height: 15),

                      const Text(
                        'Synopsis',

                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 15),

                      Text(
                        movie.description.isEmpty
                            ? 'Synopsis non disponible.'
                            : movie.description,

                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                          height: 1.8,
                        ),
                      ),

                      const SizedBox(height: 30),

                      SizedBox(
                        width: double.infinity,

                        child: ElevatedButton.icon(
                          onPressed: toggleFavorite,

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

                          style:
                          ElevatedButton.styleFrom(
                            backgroundColor: red,
                            foregroundColor:
                            Colors.white,

                            minimumSize:
                            const Size(100, 55),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      Center(
                        child: TextButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                          },

                          icon: const Icon(
                            Icons.arrow_back,
                          ),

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