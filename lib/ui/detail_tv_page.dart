import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:otaku_tracker/models/tv_show.dart';
import 'package:otaku_tracker/services/providers.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class DetailTvPage extends ConsumerStatefulWidget {
  final TvShow show;
  const DetailTvPage({super.key, required this.show});

  @override
  ConsumerState<DetailTvPage> createState() => _DetailTvPageState();
}

class _DetailTvPageState extends ConsumerState<DetailTvPage> {
  late TvShow _show;
  YoutubePlayerController? _yt;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _show = widget.show;
    _maybeFetchDetails();
  }

  Future<void> _maybeFetchDetails() async {
    setState(() => _loading = true);
    try {
      if (_show.tmdbId != null) {
        final tmdb = ref.read(tmdbServiceProvider);
        final details = await tmdb.getTvDetails(_show.tmdbId!);
        final trailerKey = await tmdb.getTvTrailerKey(_show.tmdbId!);
        if (mounted) {
          setState(
            () => _show = (details ?? _show).copyWith(trailerKey: trailerKey),
          );
        }
        if (trailerKey != null) {
          _initYt(trailerKey);
        } else {
          final yt = ref.read(youtubeServiceProvider);
          final key = await yt.searchTrailerKey(_show.name ?? '');
          if (key != null && mounted) {
            setState(() => _show = _show.copyWith(trailerKey: key));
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
      appBar: AppBar(title: Text(_show.name ?? 'Détails Série')),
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
            if (_show.poster != null)
              Center(
                child: Image.network(
                  _show.poster!,
                  height: 300,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(height: 16),
            Text(
              _show.name ?? 'Titre inconnu',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Année', _show.firstAirYear ?? 'Inconnu'),
            const SizedBox(height: 8),
            if (_show.genres != null && _show.genres!.isNotEmpty)
              Wrap(
                spacing: 8,
                children: _show.genres!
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
                _show.overview ?? 'Aucune description disponible.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            const SizedBox(height: 16),
            if (_show.trailerKey != null)
              FilledButton.icon(
                onPressed: () => _openOnYouTube(_show.trailerKey!),
                icon: const Icon(Icons.ondemand_video),
                label: const Text('Ouvrir la bande-annonce sur YouTube'),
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
