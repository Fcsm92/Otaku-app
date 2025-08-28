import 'package:graphql_flutter/graphql_flutter.dart';
import '../models/anime_manga.dart';

class AniListService {
  final GraphQLClient _client;

  AniListService(this._client);

  Future<List<Anime>> trendingAnime({int perPage = 12}) async {
    const query = '''
      query TrendingAnime(\$perPage: Int) {
        Page(page: 1, perPage: \$perPage) {
          media(type: ANIME, sort: TRENDING_DESC) {
            id
            title { romaji native }
            coverImage { large }
            genres
            episodes
            averageScore
            season
            seasonYear
            status
            description
          }
        }
      }
    ''';

    try {
      final result = await _client.query(
        QueryOptions(document: gql(query), variables: {'perPage': perPage}),
      );

      if (result.hasException) {
        print("❌ Erreur AniList (trending anime): ${result.exception}");
        return [];
      }

      final data = result.data?['Page'] as Map<String, dynamic>?;
      final media = data?['media'] as List?;
      print("📡 AniList - Trending Anime: ${media?.take(1)}");

      return (media ?? [])
          .map((e) => Anime.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print("❌ Exception AniList (trending anime): $e");
      return [];
    }
  }

  Future<List<Manga>> trendingManga({int perPage = 12}) async {
    const query = '''
      query TrendingManga(\$perPage: Int) {
        Page(page: 1, perPage: \$perPage) {
          media(type: MANGA, sort: TRENDING_DESC) {
            id
            title { romaji native }
            coverImage { large }
            genres
            chapters
            volumes
            averageScore
            status
            description
          }
        }
      }
    ''';

    try {
      final result = await _client.query(
        QueryOptions(document: gql(query), variables: {'perPage': perPage}),
      );

      if (result.hasException) {
        print("❌ Erreur AniList (trending manga): ${result.exception}");
        return [];
      }

      final data = result.data?['Page'] as Map<String, dynamic>?;
      final media = data?['media'] as List?;
      print("📡 AniList - Trending Manga: ${media?.take(1)}");

      return (media ?? [])
          .map((e) => Manga.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print("❌ Exception AniList (trending manga): $e");
      return [];
    }
  }

  Future<List<Anime>> searchAnime(String query, {int perPage = 18}) async {
    final searchQuery = '''
      query SearchAnime(\$search: String, \$perPage: Int) {
        Page(page: 1, perPage: \$perPage) {
          media(type: ANIME, search: \$search) {
            id
            title { romaji native }
            coverImage { large }
            genres
            episodes
            averageScore
            season
            seasonYear
            status
            description
          }
        }
      }
    ''';

    try {
      final result = await _client.query(
        QueryOptions(
          document: gql(searchQuery),
          variables: {'search': query, 'perPage': perPage},
        ),
      );

      if (result.hasException) {
        print("❌ Erreur AniList (search anime): ${result.exception}");
        return [];
      }

      final data = result.data?['Page'] as Map<String, dynamic>?;
      final media = data?['media'] as List?;
      print("📡 AniList - Recherche Anime: ${media?.take(1)}");

      return (media ?? [])
          .map((e) => Anime.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print("❌ Exception AniList (search anime): $e");
      return [];
    }
  }

  Future<List<Manga>> searchManga(String query, {int perPage = 18}) async {
    final searchQuery = '''
      query SearchManga(\$search: String, \$perPage: Int) {
        Page(page: 1, perPage: \$perPage) {
          media(type: MANGA, search: \$search) {
            id
            title { romaji native }
            coverImage { large }
            genres
            chapters
            volumes
            averageScore
            status
            description
          }
        }
      }
    ''';

    try {
      final result = await _client.query(
        QueryOptions(
          document: gql(searchQuery),
          variables: {'search': query, 'perPage': perPage},
        ),
      );

      if (result.hasException) {
        print("❌ Erreur AniList (search manga): ${result.exception}");
        return [];
      }

      final data = result.data?['Page'] as Map<String, dynamic>?;
      final media = data?['media'] as List?;
      print("📡 AniList - Recherche Manga: ${media?.take(1)}");

      return (media ?? [])
          .map((e) => Manga.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print("❌ Exception AniList (search manga): $e");
      return [];
    }
  }
}
