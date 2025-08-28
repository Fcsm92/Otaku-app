import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class YouTubeService {
  final String _apiKey;
  final http.Client _client;

  YouTubeService(this._client) : _apiKey = dotenv.env['YOUTUBE_API_KEY'] ?? '';

  Future<String?> searchTrailerKey(String query) async {
    try {
      final q = Uri.encodeQueryComponent('$query trailer');
      final uri = Uri.parse(
        'https://www.googleapis.com/youtube/v3/search?part=snippet&maxResults=1&type=video&safeSearch=none&q=$q&key=$_apiKey',
      );
      final res = await _client.get(uri);
      if (res.statusCode != 200) {
        print('❌ Erreur YouTube (search): ${res.statusCode} - ${res.body}');
        return null;
      }
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final items = (data['items'] as List? ?? []);
      if (items.isEmpty) return null;
      final id =
          (items.first as Map<String, dynamic>)['id'] as Map<String, dynamic>?;
      return id?['videoId'] as String?;
    } catch (e) {
      print('❌ Exception YouTube (search): $e');
      return null;
    }
  }
}
