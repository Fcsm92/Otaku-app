// lib/pages/detail_manga_page.dart
import 'package:flutter/material.dart';
import 'package:otaku_tracker/models/anime_manga.dart';

class DetailMangaPage extends StatelessWidget {
  final Manga manga;

  const DetailMangaPage({super.key, required this.manga});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(manga.titleRomaji ?? manga.titleNative ?? 'Détails Manga'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (manga.coverImageLarge != null)
              Center(
                child: Image.network(
                  manga.coverImageLarge!,
                  height: 300,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(height: 16),
            Text(
              manga.titleRomaji ?? manga.titleNative ?? 'Titre inconnu',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            if (manga.titleNative != null &&
                manga.titleRomaji != manga.titleNative)
              Text(
                manga.titleNative!,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            const SizedBox(height: 16),
            _buildInfoRow('Chapitres', manga.chapters?.toString() ?? 'Inconnu'),
            _buildInfoRow('Volumes', manga.volumes?.toString() ?? 'Inconnu'),
            _buildInfoRow('Statut', manga.status ?? 'Inconnu'),
            _buildInfoRow(
              'Score moyen',
              manga.averageScore?.toString() ?? 'Inconnu',
            ),
            const SizedBox(height: 8),
            if (manga.genres != null && manga.genres!.isNotEmpty)
              Wrap(
                spacing: 8,
                children: manga.genres!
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
              manga.description ?? 'Aucune description disponible.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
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
}
