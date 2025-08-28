import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:otaku_tracker/controllers/home_controller.dart';
import '../services/anilist_service.dart';
import '../services/omdb_service.dart';
import '../services/tmdb_service.dart';
import '../services/youtube_service.dart';
import '../services/google_books_service.dart';
import '../services/simple_cache.dart';
import '../models/anime_manga.dart';
import '../models/movie.dart';
import '../models/book.dart';
import '../models/tv_show.dart';
import '../services/open_library_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Classe pour typer les données retournées par homeDataProvider
class HomeData {
  final List<Anime> anime;
  final List<Manga> manga;
  final List<Movie> movies;
  final List<TvShow> tv;
  final List<Book> books;

  HomeData({
    required this.anime,
    required this.manga,
    required this.movies,
    required this.tv,
    required this.books,
  });
}

final homeControllerProvider = StateNotifierProvider<HomeController, HomeState>(
  (ref) {
    return HomeController();
  },
);

final cacheProvider = Provider<SimpleCache>((ref) {
  final cache = SimpleCache();
  cache.init();
  return cache;
});

final anilistServiceProvider = Provider<AniListService>((ref) {
  final client = GraphQLClient(
    link: HttpLink('https://graphql.anilist.co'),
    cache: GraphQLCache(),
  );
  return AniListService(client);
});

final omdbServiceProvider = Provider<OMDBService>((ref) {
  return OMDBService(http.Client());
});

final tmdbServiceProvider = Provider<TMDBService>((ref) {
  return TMDBService(http.Client());
});

final youtubeServiceProvider = Provider<YouTubeService>((ref) {
  return YouTubeService(http.Client());
});

final googleBooksServiceProvider = Provider<GoogleBooksService>((ref) {
  return GoogleBooksService(http.Client());
});

final openLibraryServiceProvider = Provider<OpenLibraryService>((ref) {
  return OpenLibraryService();
});

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final authStateChangesProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

final trackedMediaProvider =
    StreamProvider.autoDispose<List<Map<String, dynamic>>>((ref) {
      final userId = FirebaseAuth.instance.currentUser!.uid;
      return FirebaseFirestore.instance
          .collection('users/$userId/tracked/')
          .snapshots()
          .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
    });

final homeDataProvider = FutureProvider<HomeData>((ref) async {
  try {
    final cache = ref.read(cacheProvider);
    final ani = ref.read(anilistServiceProvider);
    final tmdb = ref.read(tmdbServiceProvider);
    final gb = ref.read(googleBooksServiceProvider);

    final shows = await tmdb.popularTv(page: 1);
    print("✅ Séries récupérées: ${shows.length}");
    for (var s in shows.take(12)) {
      print("${s.name} | Poster: ${s.poster}");
    }
    // Versionner les clés de cache pour invalider les anciennes données incomplètes
    const animeKey = 'home_anime_v2';
    const mangaKey = 'home_manga_v2';
    const moviesKey = 'home_movies_v3_tmdb';
    const tvKey = 'home_tv_v1_tmdb';
    const booksKey = 'home_books_v2';

    final cached = await Future.wait([
      cache.get(animeKey),
      cache.get(mangaKey),
      cache.get(moviesKey),
      cache.get(tvKey),
      cache.get(booksKey),
    ]);

    // Récupération des données depuis le cache ou les APIs
    final animeF = cached[0].isNotEmpty
        ? cached[0]
              .map((e) => Anime.fromJson(e as Map<String, dynamic>))
              .toList()
        : await ani.trendingAnime(perPage: 12);

    final mangaF = cached[1].isNotEmpty
        ? cached[1]
              .map((e) => Manga.fromJson(e as Map<String, dynamic>))
              .toList()
        : await ani.trendingManga(perPage: 12);

    final moviesF = cached[2].isNotEmpty
        ? cached[2]
              .map((e) => Movie.fromJson(e as Map<String, dynamic>))
              .toList()
        : await tmdb.popularMovies(page: 1);

    final tvF = cached[3].isNotEmpty
        ? cached[3]
              .map((e) => TvShow.fromTmdbDetailJson(e as Map<String, dynamic>))
              .toList()
        : await tmdb.popularTv(page: 1);

    final booksF = cached[4].isNotEmpty
        ? cached[4]
              .map((e) => Book.fromJson(e as Map<String, dynamic>))
              .toList()
        : await gb.trendingBooks(maxResults: 12);

    // Mise en cache des nouvelles données
    await Future.wait([
      cache.set(animeKey, animeF.map((e) => e.toJson()).toList()),
      cache.set(mangaKey, mangaF.map((e) => e.toJson()).toList()),
      cache.set(moviesKey, moviesF.map((e) => e.toJson()).toList()),
      cache.set(tvKey, tvF.map((e) => e.toJson()).toList()),
      cache.set(booksKey, booksF.map((e) => e.toJson()).toList()),
    ]);

    print(
      "📊 Données chargées: Anime=${animeF.length}, Manga=${mangaF.length}, Films=${moviesF.length}, Séries=${tvF.length}, Livres=${booksF.length}",
    );

    return HomeData(
      anime: animeF,
      manga: mangaF,
      movies: moviesF,
      tv: tvF,
      books: booksF,
    );
  } catch (e) {
    print("❌ Erreur dans homeDataProvider: $e");
    // Retourne des listes vides en cas d'erreur
    return HomeData(anime: [], manga: [], movies: [], tv: [], books: []);
  }
});
