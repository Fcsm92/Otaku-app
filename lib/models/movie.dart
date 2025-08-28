// lib/models/movie.dart
class Movie {
  final String? imdbId;
  final int? tmdbId;
  final String? title;
  final String? year;
  final String? poster;
  final String? type;
  final String? plot;
  final List<String>? genres;
  final String? trailerKey; // YouTube key

  Movie({
    this.imdbId,
    this.tmdbId,
    this.title,
    this.year,
    this.poster,
    this.type,
    this.plot,
    this.genres,
    this.trailerKey,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      imdbId: json['imdbID'] ?? json['imdbId'],
      tmdbId: json['tmdbId'],
      title: json['Title'] ?? json['title'],
      year: json['Year'] ?? json['year']?.toString(),
      poster: json['Poster'] ?? json['poster'],
      type: json['Type'] ?? json['type'],
      plot: json['Plot'] ?? json['plot'] ?? json['overview'],
      genres: json['Genre'] != null
          ? (json['Genre'] as String).split(', ')
          : (json['genres'] != null ? List<String>.from(json['genres']) : null),
      trailerKey: json['trailerKey'],
    );
  }

  Map<String, dynamic> toJson() => {
    'imdbId': imdbId,
    'tmdbId': tmdbId,
    'title': title,
    'year': year,
    'poster': poster,
    'type': type,
    'plot': plot,
    'genres': genres,
    'trailerKey': trailerKey,
  };

  // Factories pour TMDB
  factory Movie.fromTmdbListJson(Map<String, dynamic> json) {
    return Movie(
      tmdbId: json['id'],
      title: json['title'] ?? json['name'],
      year: (() {
        final d = json['release_date'] ?? json['first_air_date'];
        if (d == null) return null;
        final s = d.toString();
        return s.length >= 4 ? s.substring(0, 4) : s;
      })(),
      poster: json['poster_path'] != null
          ? 'https://image.tmdb.org/t/p/w500${json['poster_path']}'
          : null,
      type: 'movie',
      plot: json['overview'],
      genres: null, // Liste non incluse dans liste
    );
  }

  factory Movie.fromTmdbDetailJson(Map<String, dynamic> json) {
    return Movie(
      tmdbId: json['id'],
      imdbId: (json['imdb_id'] ?? json['external_ids']?['imdb_id']) as String?,
      title: json['title'] ?? json['name'],
      year: (() {
        final d = json['release_date'] ?? json['first_air_date'];
        if (d == null) return null;
        final s = d.toString();
        return s.length >= 4 ? s.substring(0, 4) : s;
      })(),
      poster: json['poster_path'] != null
          ? 'https://image.tmdb.org/t/p/w500${json['poster_path']}'
          : null,
      type: 'movie',
      plot: json['overview'],
      genres: (json['genres'] as List?)
          ?.map((e) => (e as Map<String, dynamic>)['name'] as String)
          .toList(),
    );
  }

  // Getters
  String get displayTitle => title ?? 'Titre inconnu';
  String get displayYear => year ?? 'Inconnu';
  String get displayPoster => poster ?? '';
  String get displayType => type ?? 'Inconnu';
  String get displayPlot => plot ?? 'Aucune description disponible.';
  List<String> get displayGenres => genres ?? [];

  Movie copyWith({
    String? imdbId,
    int? tmdbId,
    String? title,
    String? year,
    String? poster,
    String? type,
    String? plot,
    List<String>? genres,
    String? trailerKey,
  }) {
    return Movie(
      imdbId: imdbId ?? this.imdbId,
      tmdbId: tmdbId ?? this.tmdbId,
      title: title ?? this.title,
      year: year ?? this.year,
      poster: poster ?? this.poster,
      type: type ?? this.type,
      plot: plot ?? this.plot,
      genres: genres ?? this.genres,
      trailerKey: trailerKey ?? this.trailerKey,
    );
  }
}
