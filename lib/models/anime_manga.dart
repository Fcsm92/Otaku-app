// lib/models/anime_manga.dart
class Anime {
  final int? id;
  final String? titleRomaji;
  final String? titleNative;
  final String? coverImageLarge;
  final int? episodes;
  final int? chapters;
  final int? volumes;
  final String? status;
  final String? description;
  final int? averageScore;
  final Season? season;
  final int? seasonYear;
  final List<String>? genres;

  Anime({
    this.id,
    this.titleRomaji,
    this.titleNative,
    this.coverImageLarge,
    this.episodes,
    this.chapters,
    this.volumes,
    this.status,
    this.description,
    this.averageScore,
    this.season,
    this.seasonYear,
    this.genres,
  });

  factory Anime.fromJson(Map<String, dynamic> json) {
    return Anime(
      id: json['id'],
      titleRomaji: json['title']['romaji'],
      titleNative: json['title']['native'],
      coverImageLarge: json['coverImage']['large'],
      episodes: json['episodes'],
      chapters: json['chapters'],
      volumes: json['volumes'],
      status: json['status'],
      description: json['description'],
      averageScore: json['averageScore'],
      season: json['season'] != null ? Season.fromJson(json['season']) : null,
      seasonYear: json['seasonYear'],
      genres: json['genres'] != null ? List<String>.from(json['genres']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': {'romaji': titleRomaji, 'native': titleNative},
    'coverImage': {'large': coverImageLarge},
    'episodes': episodes,
    'chapters': chapters,
    'volumes': volumes,
    'status': status,
    'description': description,
    'averageScore': averageScore,
    'season': season?.toJson(),
    'seasonYear': seasonYear,
    'genres': genres,
  };

  // Getters
  String get displayTitle => titleRomaji ?? titleNative ?? 'Titre inconnu';
  String get displayCoverImage => coverImageLarge ?? '';
  String get displayEpisodes => episodes?.toString() ?? 'Inconnu';
  String get displayChapters => chapters?.toString() ?? 'Inconnu';
  String get displayVolumes => volumes?.toString() ?? 'Inconnu';
  String get displayStatus => status ?? 'Inconnu';
  String get displayScore => averageScore?.toString() ?? 'Inconnu';
  String get displaySeason => season?.name ?? 'Inconnu';
  String get displaySeasonYear => seasonYear?.toString() ?? 'Inconnu';
  String get displayDescription =>
      description ?? 'Aucune description disponible.';
  List<String> get displayGenres => genres ?? [];
}

class Manga {
  final int? id;
  final String? titleRomaji;
  final String? titleNative;
  final String? coverImageLarge;
  final int? chapters;
  final int? volumes;
  final String? status;
  final String? description;
  final int? averageScore;
  final List<String>? genres;

  Manga({
    this.id,
    this.titleRomaji,
    this.titleNative,
    this.coverImageLarge,
    this.chapters,
    this.volumes,
    this.status,
    this.description,
    this.averageScore,
    this.genres,
  });

  factory Manga.fromJson(Map<String, dynamic> json) {
    return Manga(
      id: json['id'],
      titleRomaji: json['title']['romaji'],
      titleNative: json['title']['native'],
      coverImageLarge: json['coverImage']['large'],
      chapters: json['chapters'],
      volumes: json['volumes'],
      status: json['status'],
      description: json['description'],
      averageScore: json['averageScore'],
      genres: json['genres'] != null ? List<String>.from(json['genres']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': {'romaji': titleRomaji, 'native': titleNative},
    'coverImage': {'large': coverImageLarge},
    'chapters': chapters,
    'volumes': volumes,
    'status': status,
    'description': description,
    'averageScore': averageScore,
    'genres': genres,
  };

  // Getters
  String get displayTitle => titleRomaji ?? titleNative ?? 'Titre inconnu';
  String get displayCoverImage => coverImageLarge ?? '';
  String get displayChapters => chapters?.toString() ?? 'Inconnu';
  String get displayVolumes => volumes?.toString() ?? 'Inconnu';
  String get displayStatus => status ?? 'Inconnu';
  String get displayScore => averageScore?.toString() ?? 'Inconnu';
  String get displayDescription =>
      description ?? 'Aucune description disponible.';
  List<String> get displayGenres => genres ?? [];
}

class Season {
  final int? year;
  final String? season;

  Season({this.year, this.season});

  factory Season.fromJson(dynamic json) {
    // Supporte deux formats:
    // - String: 'WINTER' | 'SPRING' | 'SUMMER' | 'FALL'
    // - Map: { 'year': ..., 'season': ... }
    if (json is String) {
      return Season(season: json);
    }
    if (json is Map<String, dynamic>) {
      return Season(year: json['year'], season: json['season']);
    }
    return Season();
  }

  Map<String, dynamic> toJson() => {'year': year, 'season': season};

  String get name => season ?? 'Inconnu';
}
