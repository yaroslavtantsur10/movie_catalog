import 'dart:convert';

import 'package:http/http.dart' as http;

/// Клієнт зовнішнього REST API TVmaze.
class MovieApi {
  final http.Client _client;

  /// Створює клієнт для виконання HTTP-запитів.
  MovieApi(this._client);

  /// Виконує пошук серіалів за назвою.
  Future<List<Map<String, dynamic>>> search(String query) async {
    if (query.trim().isEmpty) {
      throw ArgumentError('Пошуковий запит не може бути порожнім.');
    }

    final uri = Uri.https('api.tvmaze.com', '/search/shows', {'q': query});

    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw http.ClientException('HTTP-помилка: ${response.statusCode}', uri);
    }

    final data = jsonDecode(utf8.decode(response.bodyBytes));

    if (data is! List) {
      throw const FormatException('Очікується масив JSON.');
    }

    final results = <Map<String, dynamic>>[];

    for (final item in data) {
      if (item is Map<String, dynamic>) {
        final show = item['show'];

        if (show is Map<String, dynamic>) {
          results.add(show);
        }
      }
    }

    return results;
  }
}
