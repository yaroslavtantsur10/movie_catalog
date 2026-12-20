import 'dart:convert';

import 'package:movie_catalog/movie_catalog.dart';

/// Демонстрація перетворення фільмів у JSON.
void main() {
  final movie = Movie.fromCsv(
    'Inception;Christopher Nolan;2010;148;Sci-Fi;8.8',
  );

  print('=== Лабораторна робота №4 ===');

  print('\n--- Початковий об’єкт ---');
  print(movie);

  final json = MovieJson.toJson(movie);

  final encoded = const JsonEncoder.withIndent('  ').convert(json);

  print('\n--- Серіалізація JSON ---');
  print(encoded);

  final Object? decoded = jsonDecode(encoded);
  if (decoded is! Map<String, Object?>) {
    throw const FormatException('Очікується об’єкт JSON');
  }
  final restored = MovieJson.fromJson(decoded);

  print('\n--- Десеріалізація JSON ---');
  print(restored);

  print('\nОб’єкти однакові: ${movie == restored}');

  print('\n--- Перевірка некоректних даних ---');

  try {
    MovieJson.fromJson({'title': 'Invalid movie'});
  } on FormatException catch (error) {
    print('Помилку перехоплено: ${error.message}');
  }
}
