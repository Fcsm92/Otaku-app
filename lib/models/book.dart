// lib/models/book.dart
class Book {
  final String? id;
  final String? title;
  final String? subtitle;
  final String? coverImage;
  final List<String>? authors;
  final String? publisher;
  final String? publishedDate;
  final int? pageCount;
  final List<String>? categories;
  final String? description;

  Book({
    this.id,
    this.title,
    this.subtitle,
    this.coverImage,
    this.authors,
    this.publisher,
    this.publishedDate,
    this.pageCount,
    this.categories,
    this.description,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'],
      title: json['volumeInfo']['title'],
      subtitle: json['volumeInfo']['subtitle'],
      coverImage: json['volumeInfo']['imageLinks']?['thumbnail'],
      authors: json['volumeInfo']['authors'] != null
          ? List<String>.from(json['volumeInfo']['authors'])
          : null,
      publisher: json['volumeInfo']['publisher'],
      publishedDate: json['volumeInfo']['publishedDate'],
      pageCount: json['volumeInfo']['pageCount'],
      categories: json['volumeInfo']['categories'] != null
          ? List<String>.from(json['volumeInfo']['categories'])
          : null,
      description: json['volumeInfo']['description'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'volumeInfo': {
      'title': title,
      'subtitle': subtitle,
      'imageLinks': {'thumbnail': coverImage},
      'authors': authors,
      'publisher': publisher,
      'publishedDate': publishedDate,
      'pageCount': pageCount,
      'categories': categories,
      'description': description,
    },
  };

  // Getters
  String get displayTitle => title ?? 'Titre inconnu';
  String get displaySubtitle => subtitle ?? '';
  String get displayCoverImage => coverImage ?? '';
  String get displayAuthors => authors?.join(', ') ?? 'Inconnu';
  String get displayPublisher => publisher ?? 'Inconnu';
  String get displayPublishedDate => publishedDate ?? 'Inconnu';
  String get displayPageCount => pageCount?.toString() ?? 'Inconnu';
  String get displayDescription =>
      description ?? 'Aucune description disponible.';
  List<String> get displayCategories => categories ?? [];
}
