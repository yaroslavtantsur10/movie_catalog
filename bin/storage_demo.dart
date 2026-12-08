import 'dart:convert';
import 'dart:io';

import 'package:movie_catalog/movie_catalog.dart';
import 'package:movie_catalog/src/movie_storage.dart';

/// Демонстрація роботи з файловою системою.
Future<void> main() async {
  final storage = MovieStorage();

  final movies = movieData
      .map(parseMovie)
      .whereType<Movie>()
      .where((movie) => validateMovie(movie).isEmpty)
      .toList();

  final jsonPath = storage.dataPath('movies.json');
  final csvPath = storage.dataPath('movies.csv');

  print('=== Робота з файловою системою ===');

  print('\n--- Збереження JSON ---');

  await storage.saveJson(jsonPath, movies);

  print('Файл створено: $jsonPath');
  print('Збережено фільмів: ${movies.length}');
  print('Розмір файлу: ${await File(jsonPath).length()} байт');

  print('\n--- Завантаження JSON ---');

  final loaded = await storage.loadJson(jsonPath);

  print('Завантажено фільмів: ${loaded.length}');
  print('Середній рейтинг: ${averageRating(loaded).toStringAsFixed(2)}');

  print('\n--- Потокове читання CSV ---');

  await File(csvPath).writeAsString(movieData.join('\n'), encoding: utf8);

  var count = 0;

  await for (final movie in storage.readCsv(csvPath)) {
    print(movie);
    count++;
  }

  print('Коректних записів: $count');
  print('Пропущено записів: ${movieData.length - count}');

  print('\n--- Обробка файлових помилок ---');

  try {
    await storage.loadJson(storage.dataPath('missing.json'));
  } on FileSystemException {
    print('Помилку перехоплено: файл не знайдено.');
  }

  print('\nРоботу з файлами завершено.');
}
