import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/book.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class GoogleBooksService {
  final String _apiKey;
  final http.Client _client;

  GoogleBooksService(this._client)
    : _apiKey = dotenv.env['GOOGLE_BOOKS_API_KEY'] ?? '';
  Future<List<Book>> trendingBooks({int maxResults = 12}) async {
    try {
      final response = await _client.get(
        Uri.parse(
          'https://www.googleapis.com/books/v1/volumes?q=subject:fiction&orderBy=newest&maxResults=$maxResults&key=$_apiKey',
        ),
      );

      if (response.statusCode != 200) {
        print(
          "❌ Erreur Google Books (tendances): ${response.statusCode} - ${response.body}",
        );
        return [];
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final items =
          (data['items'] as List?)
              ?.map((e) => Book.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];
      print("📡 Google Books - Livres tendances: ${items.take(1)}");
      return items;
    } catch (e) {
      print("❌ Exception Google Books (tendances): $e");
      return [];
    }
  }

  Future<List<Book>> searchBooks(String query, {int maxResults = 18}) async {
    try {
      final response = await _client.get(
        Uri.parse(
          'https://www.googleapis.com/books/v1/volumes?q=$query&maxResults=$maxResults&key=$_apiKey',
        ),
      );

      if (response.statusCode != 200) {
        print(
          "❌ Erreur Google Books (recherche): ${response.statusCode} - ${response.body}",
        );
        return [];
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final items =
          (data['items'] as List?)
              ?.map((e) => Book.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];
      print("📡 Google Books - Recherche: ${items.take(1)}");
      return items;
    } catch (e) {
      print("❌ Exception Google Books (recherche): $e");
      return [];
    }
  }
}
