class TvShow {
  final int? tmdbId;
  final String? name;
  final String? firstAirYear;
  final String? poster;
  final String? overview;
  final List<String>? genres;
  final String? trailerKey;

  TvShow({
    this.tmdbId,
    this.name,
    this.firstAirYear,
    this.poster,
    this.overview,
    this.genres,
    this.trailerKey,
  });

  factory TvShow.fromTmdbListJson(Map<String, dynamic> json) {
    return TvShow(
      tmdbId: json['id'],
      name: json['name'] ?? json['original_name'],
      firstAirYear: (() {
        final d = json['first_air_date'];
        if (d == null) return null;
        final s = d.toString();
        return s.length >= 4 ? s.substring(0, 4) : s;
      })(),
      poster: json['poster_path'] != null
          ? 'https://image.tmdb.org/t/p/w500${json['poster_path']}'
          : null,
      overview: json['overview'],
    );
  }

  factory TvShow.fromTmdbDetailJson(Map<String, dynamic> json) {
    return TvShow(
      tmdbId: json['id'],
      name: json['name'] ?? json['original_name'],
      firstAirYear: (() {
        final d = json['first_air_date'];
        if (d == null) return null;
        final s = d.toString();
        return s.length >= 4 ? s.substring(0, 4) : s;
      })(),
      poster: json['poster_path'] != null
          ? 'https://image.tmdb.org/t/p/w500${json['poster_path']}'
          : null,
      overview: json['overview'],
      genres: (json['genres'] as List?)
          ?.map((e) => (e as Map<String, dynamic>)['name'] as String)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'tmdbId': tmdbId,
    'name': name,
    'firstAirYear': firstAirYear,
    'poster': poster,
    'overview': overview,
    'genres': genres,
    'trailerKey': trailerKey,
  };

  TvShow copyWith({
    int? tmdbId,
    String? name,
    String? firstAirYear,
    String? poster,
    String? overview,
    List<String>? genres,
    String? trailerKey,
  }) {
    return TvShow(
      tmdbId: tmdbId ?? this.tmdbId,
      name: name ?? this.name,
      firstAirYear: firstAirYear ?? this.firstAirYear,
      poster: poster ?? this.poster,
      overview: overview ?? this.overview,
      genres: genres ?? this.genres,
      trailerKey: trailerKey ?? this.trailerKey,
    );
  }

  String get displayTitle => name ?? 'Titre inconnu';
  String get displayYear => firstAirYear ?? 'Inconnu';
  String get displayPoster => poster ?? '';
  String get displayOverview => overview ?? 'Aucune description disponible.';
  List<String> get displayGenres => genres ?? [];
}
