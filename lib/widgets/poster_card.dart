// lib/widgets/poster_card.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:otaku_tracker/models/anime_manga.dart';
import 'package:otaku_tracker/models/movie.dart';
import 'package:otaku_tracker/models/book.dart';

class PosterCard extends StatelessWidget {
  final String? imageUrl;
  final String? title;
  final int index;
  final void Function()? onTap; // Fonction appelée au clic
  final dynamic item; // Objet complet (Anime, Movie, Book, Manga)

  const PosterCard({
    super.key,
    this.imageUrl,
    this.title,
    this.index = 0,
    this.onTap, // Ajout du paramètre onTap
    this.item, // Ajout du paramètre item
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap, // Gestion du clic
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
        child: SizedBox(
          width: 140,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 4,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: imageUrl == null
                      ? Container(color: Theme.of(context).colorScheme.surface)
                      : CachedNetworkImage(
                          imageUrl: imageUrl!,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Container(
                            color: Theme.of(
                              context,
                            ).colorScheme.secondary.withOpacity(0.35),
                          ),
                          errorWidget: (_, __, ___) => Container(
                            color: Theme.of(
                              context,
                            ).colorScheme.secondary.withOpacity(0.35),
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                flex: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 2),
                    _buildMeta(context),
                  ],
                ),
              ),
            ],
          ),
        ),
        builder: (context, t, child) {
          return Opacity(
            opacity: t,
            child: Transform.scale(scale: 0.98 + 0.02 * t, child: child),
          );
        },
      ),
    );
  }

  Widget _buildMeta(BuildContext context) {
    TextStyle style = Theme.of(context).textTheme.labelSmall!.copyWith(
      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
    );

    if (item is Anime) {
      final a = item as Anime;
      final score = a.averageScore != null ? '★ ${a.averageScore}' : null;
      final eps = a.episodes != null ? '${a.episodes} ep' : null;
      final season = a.seasonYear != null ? '${a.seasonYear}' : null;
      final parts = [
        score,
        eps,
        season,
      ].where((e) => (e ?? '').isNotEmpty).cast<String>().toList();
      return Text(
        parts.isEmpty ? '' : parts.join(' • '),
        style: style,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }
    if (item is Manga) {
      final m = item as Manga;
      final ch = m.chapters != null ? '${m.chapters} chap' : null;
      final vol = m.volumes != null ? '${m.volumes} vol' : null;
      final score = m.averageScore != null ? '★ ${m.averageScore}' : null;
      final parts = [
        score,
        ch,
        vol,
      ].where((e) => (e ?? '').isNotEmpty).cast<String>().toList();
      return Text(
        parts.isEmpty ? '' : parts.join(' • '),
        style: style,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }
    if (item is Movie) {
      final m = item as Movie;
      final year = m.year;
      return Text(
        year ?? '',
        style: style,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }
    if (item is Book) {
      final b = item as Book;
      final authors = b.authors?.join(', ');
      return Text(
        authors ?? '',
        style: style,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }
    return const SizedBox.shrink();
  }
}
