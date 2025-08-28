import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/movie.dart';
import '../models/tv_show.dart';

class TMDBService {
  final String _apiKey;
  final http.Client _client;

  TMDBService(this._client) : _apiKey = dotenv.env['TMDB_KEY'] ?? '';

  static const String _base = 'https://api.themoviedb.org/3';

  Future<List<Movie>> popularMovies({int page = 1}) async {
    try {
      final uri = Uri.parse(
        '$_base/movie/popular?language=fr-FR&page=$page&api_key=$_apiKey',
      );
      final res = await _client.get(uri);
      if (res.statusCode != 200) {
        print('❌ Erreur TMDB (popularMovies): ${res.statusCode} - ${res.body}');
        return [];
      }
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final results = (data['results'] as List? ?? []);
      return results
          .map((e) => Movie.fromTmdbListJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('❌ Exception TMDB (popularMovies): $e');
      return [];
    }
  }

  Future<Movie?> getMovieDetails(int tmdbId) async {
    try {
      final uri = Uri.parse(
        '$_base/movie/$tmdbId?language=fr-FR&append_to_response=external_ids&api_key=$_apiKey',
      );
      final res = await _client.get(uri);
      if (res.statusCode != 200) {
        print('❌ Erreur TMDB (details): ${res.statusCode} - ${res.body}');
        return null;
      }
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return Movie.fromTmdbDetailJson(data);
    } catch (e) {
      print('❌ Exception TMDB (details): $e');
      return null;
    }
  }

  Future<String?> getMovieTrailerKey(int tmdbId) async {
    try {
      final uri = Uri.parse(
        '$_base/movie/$tmdbId/videos?language=fr-FR&api_key=$_apiKey',
      );
      final res = await _client.get(uri);
      if (res.statusCode != 200) {
        print('❌ Erreur TMDB (videos): ${res.statusCode} - ${res.body}');
        return null;
      }
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final results = (data['results'] as List? ?? [])
          .map((e) => e as Map<String, dynamic>)
          .where((e) => (e['site'] == 'YouTube') && (e['type'] == 'Trailer'))
          .toList();
      if (results.isEmpty) return null;
      return results.first['key'] as String?;
    } catch (e) {
      print('❌ Exception TMDB (videos): $e');
      return null;
    }
  }

  Future<List<Movie>> searchMovies(String query, {int page = 1}) async {
    try {
      final uri = Uri.parse(
        '$_base/search/movie?query=${Uri.encodeQueryComponent(query)}&language=fr-FR&page=$page&api_key=$_apiKey',
      );
      final res = await _client.get(uri);
      if (res.statusCode != 200) {
        print('❌ Erreur TMDB (search): ${res.statusCode} - ${res.body}');
        return [];
      }
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final results = (data['results'] as List? ?? []);
      return results
          .map((e) => Movie.fromTmdbListJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('❌ Exception TMDB (search): $e');
      return [];
    }
  }

  // ==== TV ====
  Future<List<TvShow>> popularTv({int page = 1}) async {
    try {
      final uri = Uri.parse(
        '$_base/tv/popular?language=fr-FR&page=$page&api_key=$_apiKey',
      );
      final res = await _client.get(uri);
      if (res.statusCode != 200) {
        print('❌ Erreur TMDB (popularTv): ${res.statusCode} - ${res.body}');
        return [];
      }
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final results = (data['results'] as List? ?? []);
      return results
          .map((e) => TvShow.fromTmdbListJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('❌ Exception TMDB (popularTv): $e');
      return [];
    }
  }

  Future<TvShow?> getTvDetails(int tmdbId) async {
    try {
      final uri = Uri.parse(
        '$_base/tv/$tmdbId?language=fr-FR&api_key=$_apiKey',
      );
      final res = await _client.get(uri);
      if (res.statusCode != 200) {
        print('❌ Erreur TMDB (tv details): ${res.statusCode} - ${res.body}');
        return null;
      }
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return TvShow.fromTmdbDetailJson(data);
    } catch (e) {
      print('❌ Exception TMDB (tv details): $e');
      return null;
    }
  }

  Future<String?> getTvTrailerKey(int tmdbId) async {
    try {
      final uri = Uri.parse(
        '$_base/tv/$tmdbId/videos?language=fr-FR&api_key=$_apiKey',
      );
      final res = await _client.get(uri);
      if (res.statusCode != 200) {
        print('❌ Erreur TMDB (tv videos): ${res.statusCode} - ${res.body}');
        return null;
      }
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final results = (data['results'] as List? ?? [])
          .map((e) => e as Map<String, dynamic>)
          .where((e) => (e['site'] == 'YouTube') && (e['type'] == 'Trailer'))
          .toList();
      if (results.isEmpty) return null;
      return results.first['key'] as String?;
    } catch (e) {
      print('❌ Exception TMDB (tv videos): $e');
      return null;
    }
  }
}
