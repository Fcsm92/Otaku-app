// lib/pages/detail_anime_page.dart
import 'package:flutter/material.dart';
import 'package:otaku_tracker/models/anime_manga.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:otaku_tracker/services/providers.dart';
import 'package:otaku_tracker/services/tracked_items.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class DetailAnimePage extends ConsumerStatefulWidget {
  final Anime anime;

  const DetailAnimePage({super.key, required this.anime});

  @override
  ConsumerState<DetailAnimePage> createState() => _DetailAnimePageState();
}

class _DetailAnimePageState extends ConsumerState<DetailAnimePage> {
  YoutubePlayerController? _yt;
  String? _trailerKey;

  @override
  void initState() {
    super.initState();
    _loadTrailer();
  }

  Future<void> _loadTrailer() async {
    // No loading UI for trailer fetch to keep UI simple
    try {
      // AniList ne fournit pas directement la vidéo; fallback YouTube avec le titre
      final yt = ref.read(youtubeServiceProvider);
      final query = widget.anime.titleRomaji ?? widget.anime.titleNative ?? '';
      if (query.isNotEmpty) {
        final key = await yt.searchTrailerKey('$query trailer anime');
        if (key != null && mounted) {
          setState(() {
            _trailerKey = key;
            _yt = YoutubePlayerController(
              initialVideoId: key,
              flags: const YoutubePlayerFlags(autoPlay: false, mute: false),
            );
          });
        }
      }
    } finally {}
  }

  @override
  Widget build(BuildContext context) {
    final anime = widget.anime;
    return Scaffold(
      appBar: AppBar(
        title: Text(anime.titleRomaji ?? anime.titleNative ?? 'Détails Anime'),
      ),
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
            if (anime.coverImageLarge != null)
              Center(
                child: Image.network(
                  anime.coverImageLarge!,
                  height: 300,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(height: 16),
            Text(
              anime.titleRomaji ?? anime.titleNative ?? 'Titre inconnu',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            if (anime.titleNative != null &&
                anime.titleRomaji != anime.titleNative)
              Text(
                anime.titleNative!,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            const SizedBox(height: 16),
            _buildInfoRow('Episodes', anime.episodes?.toString() ?? 'Inconnu'),
            _buildInfoRow('Statut', anime.status ?? 'Inconnu'),
            _buildInfoRow('Saison', anime.season?.name ?? 'Inconnu'),
            _buildInfoRow('Année', anime.seasonYear?.toString() ?? 'Inconnu'),
            _buildInfoRow(
              'Score moyen',
              anime.averageScore?.toString() ?? 'Inconnu',
            ),
            const SizedBox(height: 8),
            if (anime.genres != null && anime.genres!.isNotEmpty)
              Wrap(
                spacing: 8,
                children: anime.genres!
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
            Text(
              anime.description ?? 'Aucune description disponible.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            if (_trailerKey != null)
              FilledButton.icon(
                onPressed: () => _openOnYouTube(_trailerKey!),
                icon: const Icon(Icons.ondemand_video),
                label: const Text('Ouvrir la bande-annonce sur YouTube'),
              ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: () {
                // Logique pour ajouter au suivi
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Ajouté au suivi !')),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Ajouter au suivi'),
            ),
            ElevatedButton(
              onPressed: () async {
                await ref
                    .read(trackedServiceProvider)
                    .addToTracked(
                      type: 'anime',
                      sourceId: anime.id.toString(),
                      sourceType: 'anilist',
                      title: anime.displayTitle,
                      status: 'watching',
                      metadata: {
                        'coverImageUrl': anime.displayCoverImage,
                        'totalEpisodes': anime.episodes,
                      },
                    );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '${anime.displayTitle} ajouté à votre liste !',
                    ),
                  ),
                );
              },
              child: Text('Ajouter à ma liste'),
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

  Future<void> _openOnYouTube(String key) async {
    final url = Uri.parse('https://www.youtube.com/watch?v=$key');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Impossible d'ouvrir YouTube")),
        );
      }
    }
  }

  @override
  void dispose() {
    _yt?.dispose();
    super.dispose();
  }
}
