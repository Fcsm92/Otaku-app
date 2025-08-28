// lib/services/open_library_service.dart
class OpenLibraryService {
  // Constructeur vide (implicite en Dart, pas besoin de l'écrire)
  // OpenLibraryService(); // <-- Optionnel, déjà présent par défaut

  String? coverUrlFromIsbn(String? isbn, {String size = 'M'}) {
    if (isbn == null || isbn.isEmpty) return null;
    return 'https://covers.openlibrary.org/b/isbn/$isbn-$size.jpg';
  }

  String? coverUrlFromIdentifiers(
    List<dynamic>? identifiers, {
    String size = 'M',
  }) {
    if (identifiers == null) return null;
    final String? isbn =
        identifiers.firstWhere(
              (identifier) =>
                  (identifier as Map<String, dynamic>)['type'] == 'ISBN_10' ||
                  (identifier)['type'] == 'ISBN_13',
              orElse: () => null,
            )?['identifier']
            as String?;
    return coverUrlFromIsbn(isbn, size: size);
  }
}
