import 'dart:convert';

import 'package:http/http.dart' as http;

import 'tvmaze_show.dart';

/// Клієнт зовнішнього REST API TVmaze.
class MovieApi {
  final http.Client _client;

  MovieApi(this._client);

  /// Виконує пошук серіалів за назвою.
  Future<List<TvMazeShow>> search(String query) async {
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

    final Object? data = jsonDecode(utf8.decode(response.bodyBytes));

    if (data is! List<Object?>) {
      throw const FormatException('Очікується масив JSON.');
    }

    final results = <TvMazeShow>[];

    for (final item in data) {
      if (item is! Map<String, Object?>) {
        throw const FormatException('Некоректний результат пошуку');
      }

      final show = item['show'];

      if (show is! Map<String, Object?>) {
        throw const FormatException('Некоректний об’єкт show');
      }

      results.add(TvMazeShow.fromJson(show));
    }

    return results;
  }
}
