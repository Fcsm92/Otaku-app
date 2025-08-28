// lib/widgets/section_widget.dart
import 'package:flutter/material.dart';
import 'poster_card.dart';

class SectionWidget extends StatelessWidget {
  final String title;
  final List items;
  final String? Function(dynamic) imageUrlGetter;
  final String? Function(dynamic) titleGetter;
  final void Function(dynamic)? onTap; // Ajout du paramètre onTap

  const SectionWidget({
    super.key,
    required this.title,
    required this.items,
    required this.imageUrlGetter,
    required this.titleGetter,
    this.onTap, // Ajout du paramètre onTap
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
        ),
        SizedBox(
          height: 280,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            scrollDirection: Axis.horizontal,
            itemBuilder: (_, i) => PosterCard(
              imageUrl: imageUrlGetter(items[i]),
              title: titleGetter(items[i]),
              index: i,
              onTap: onTap != null
                  ? () => onTap!(items[i])
                  : null, // Transmission de onTap et item
              item: items[i], // Transmission de l'objet complet
            ),
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemCount: items.length,
          ),
        ),
      ],
    );
  }
}
