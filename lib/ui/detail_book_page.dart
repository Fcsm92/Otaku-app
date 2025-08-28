// lib/pages/detail_book_page.dart
import 'package:flutter/material.dart';
import 'package:otaku_tracker/models/book.dart';

class DetailBookPage extends StatelessWidget {
  final Book book;

  const DetailBookPage({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(book.title ?? 'Détails Livre')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (book.coverImage != null)
              Center(
                child: Image.network(
                  book.coverImage!,
                  height: 300,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(height: 16),
            Text(
              book.title ?? 'Titre inconnu',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            if (book.subtitle != null)
              Text(
                book.subtitle!,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            const SizedBox(height: 16),
            if (book.authors != null && book.authors!.isNotEmpty)
              _buildInfoRow('Auteurs', book.authors!.join(', ')),
            if (book.publisher != null)
              _buildInfoRow('Éditeur', book.publisher!),
            if (book.publishedDate != null)
              _buildInfoRow('Date de publication', book.publishedDate!),
            if (book.pageCount != null)
              _buildInfoRow('Pages', book.pageCount.toString()),
            const SizedBox(height: 8),
            if (book.categories != null && book.categories!.isNotEmpty)
              Wrap(
                spacing: 8,
                children: book.categories!
                    .map(
                      (category) => Chip(
                        label: Text(category),
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.secondaryContainer,
                      ),
                    )
                    .toList(),
              ),
            const SizedBox(height: 16),
            Text('Description', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              book.description ?? 'Aucune description disponible.',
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
