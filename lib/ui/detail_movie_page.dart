// lib/pages/detail_movie_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:otaku_tracker/models/movie.dart';
import 'package:otaku_tracker/services/providers.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class DetailMoviePage extends ConsumerStatefulWidget {
  final Movie movie;

  const DetailMoviePage({super.key, required this.movie});

  @override
  ConsumerState<DetailMoviePage> createState() => _DetailMoviePageState();
}

class _DetailMoviePageState extends ConsumerState<DetailMoviePage> {
  late Movie _movie;
  bool _loading = false;
  YoutubePlayerController? _yt;

  @override
  void initState() {
    super.initState();
    _movie = widget.movie;
    _maybeFetchDetails();
  }

  Future<void> _maybeFetchDetails() async {
    setState(() => _loading = true);
    try {
      // Détails TMDB si disponible
      if (_movie.tmdbId != null) {
        final tmdb = ref.read(tmdbServiceProvider);
        final details = await tmdb.getMovieDetails(_movie.tmdbId!);
        final trailerKey = await tmdb.getMovieTrailerKey(_movie.tmdbId!);
        if (mounted) {
          setState(() {
            _movie = (details ?? _movie).copyWith(trailerKey: trailerKey);
          });
        }
        if (trailerKey != null) {
          _initYt(trailerKey);
        } else {
          // Fallback YouTube
          final yt = ref.read(youtubeServiceProvider);
          final key = await yt.searchTrailerKey(_movie.title ?? '');
          if (key != null && mounted) {
            setState(() => _movie = _movie.copyWith(trailerKey: key));
            _initYt(key);
          }
        }
      } else if ((_movie.plot == null || _movie.plot!.isEmpty) &&
          _movie.imdbId != null &&
          _movie.imdbId!.isNotEmpty) {
        // Fallback détails OMDb
        final omdb = ref.read(omdbServiceProvider);
        final cache = ref.read(cacheProvider);
        final full = await omdb.getMovieDetailsById(
          _movie.imdbId!,
          cache: cache,
        );
        if (full != null && mounted) {
          setState(() => _movie = full);
        }
        // Trailer via YouTube si aucun TMDB id
        if (_movie.trailerKey == null) {
          final yt = ref.read(youtubeServiceProvider);
          final key = await yt.searchTrailerKey(_movie.title ?? '');
          if (key != null && mounted) {
            setState(() => _movie = _movie.copyWith(trailerKey: key));
            _initYt(key);
          }
        }
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_movie.title ?? 'Détails Film')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_yt != null)
              AspectRatio(
                aspectRatio: 16 / 9,
                child: YoutubePlayer(controller: _yt!),
              ),
            const SizedBox(height: 12),
            if (_movie.poster != null)
              Center(
                child: Image.network(
                  _movie.poster!,
                  height: 300,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(height: 16),
            Text(
              _movie.title ?? 'Titre inconnu',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Année', _movie.year ?? 'Inconnu'),
            _buildInfoRow('IMDb ID', _movie.imdbId ?? 'Inconnu'),
            _buildInfoRow('Type', _movie.type ?? 'Inconnu'),
            const SizedBox(height: 8),
            if (_movie.genres != null && _movie.genres!.isNotEmpty)
              Wrap(
                spacing: 8,
                children: _movie.genres!
                    .map(
                      (genre) => Chip(
                        label: Text(genre),
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.secondaryContainer,
                      ),
                    )
                    .toList(),
              ),
            const SizedBox(height: 16),
            Text('Synopsis', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else
              Text(
                _movie.plot ?? 'Aucune description disponible.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            const SizedBox(height: 16),
            if (_movie.trailerKey != null)
              FilledButton.icon(
                onPressed: () => _openOnYouTube(_movie.trailerKey!),
                icon: const Icon(Icons.ondemand_video),
                label: const Text('Ouvrir la bande-annonce sur YouTube'),
              ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Ajouté au suivi !')),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Ajouter au suivi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _initYt(String key) {
    _yt = YoutubePlayerController(
      initialVideoId: key,
      flags: const YoutubePlayerFlags(autoPlay: false, mute: false),
    );
  }

  Future<void> _openOnYouTube(String key) async {
    final url = Uri.parse('https://www.youtube.com/watch?v=$key');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Impossible d'ouvrir YouTube")),
      );
    }
  }

  @override
  void dispose() {
    _yt?.dispose();
    super.dispose();
  }
}
