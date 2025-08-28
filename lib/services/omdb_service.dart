import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/movie.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:otaku_tracker/services/simple_cache.dart';

class OMDBService {
  final String _apiKey;
  final http.Client _client;

  OMDBService(this._client) : _apiKey = dotenv.env['OMDB_KEY'] ?? '';
  static const _cacheTtl = Duration(hours: 12);

  Future<Movie?> getMovieDetailsById(
    String imdbId, {
    SimpleCache? cache,
  }) async {
    try {
      // Cache clé: details_omdb_<imdbId>
      final key = 'details_omdb_$imdbId';
      if (cache != null) {
        final cached = await cache.getValue(key);
        if (cached is Map<String, dynamic>) {
          return Movie.fromJson(cached);
        }
      }
      final response = await _client.get(
        Uri.parse(
          'https://www.omdbapi.com/?i=$imdbId&plot=full&apikey=$_apiKey',
        ),
      );
      if (response.statusCode != 200) {
        print(
          "❌ Erreur OMDB (détails): ${response.statusCode} - ${response.body}",
        );
        return null;
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['Response'] == 'False') {
        print("❌ OMDB erreur (détails): ${data['Error']}");
        return null;
      }
      final movie = Movie.fromJson(data);
      if (cache != null) {
        await cache.set(key, movie.toJson(), ttl: _cacheTtl);
      }
      return movie;
    } catch (e) {
      print("❌ Exception OMDB (détails): $e");
      return null;
    }
  }

  Future<List<Movie>> searchMovies(String query) async {
    try {
      final response = await _client.get(
        Uri.parse('https://www.omdbapi.com/?s=$query&apikey=$_apiKey'),
      );

      if (response.statusCode != 200) {
        print(
          "❌ Erreur OMDB (recherche): ${response.statusCode} - ${response.body}",
        );
        return [];
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['Response'] == 'False') {
        print("❌ OMDB erreur: ${data['Error']}");
        return [];
      }

      final basic =
          (data['Search'] as List?)
              ?.map((e) => Movie.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];

      // Enrichir avec les détails (genre, plot, etc.)
      final detailed = await Future.wait(
        basic.map((m) async {
          if (m.imdbId != null) {
            final full = await getMovieDetailsById(m.imdbId!, cache: null);
            return full ?? m;
          }
          return m;
        }),
      );
      print("📡 OMDB - Films trouvés (détaillés): ${detailed.take(1)}");
      return detailed;
    } catch (e) {
      print("❌ Exception OMDB (recherche): $e");
      return [];
    }
  }

  Future<List<Movie>> heuristicPopular({int limit = 12}) async {
    // Exemple: Récupérer des films populaires (à adapter selon tes critères)
    try {
      final response = await _client.get(
        Uri.parse(
          'https://www.omdbapi.com/?s=marvel&type=movie&apikey=$_apiKey',
        ),
      );

      if (response.statusCode != 200) {
        print(
          "❌ Erreur OMDB (populaires): ${response.statusCode} - ${response.body}",
        );
        return [];
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['Response'] == 'False') {
        print("❌ OMDB erreur (populaires): ${data['Error']}");
        return [];
      }

      final basic =
          (data['Search'] as List?)
              ?.take(limit)
              .map((e) => Movie.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];

      final detailed = await Future.wait(
        basic.map((m) async {
          if (m.imdbId != null) {
            final full = await getMovieDetailsById(m.imdbId!, cache: null);
            return full ?? m;
          }
          return m;
        }),
      );
      print("📡 OMDB - Films populaires (détaillés): ${detailed.take(1)}");
      return detailed;
    } catch (e) {
      print("❌ Exception OMDB (populaires): $e");
      return [];
    }
  }
}
