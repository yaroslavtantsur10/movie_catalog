import 'dart:io';

import 'package:args/args.dart';
import 'package:movie_catalog/movie_catalog.dart';
import 'package:movie_catalog/src/movie_storage.dart';

/// Консольний інтерфейс каталогу фільмів.
Future<void> main(List<String> arguments) async {
  final parser = ArgParser()
    ..addFlag('help', abbr: 'h', negatable: false, help: 'Показати довідку')
    ..addOption(
      'file',
      abbr: 'f',
      defaultsTo: 'data/movies.json',
      help: 'Шлях до JSON-файлу',
    )
    ..addOption(
      'min-rating',
      abbr: 'r',
      defaultsTo: '0',
      help: 'Мінімальний рейтинг фільму',
    )
    ..addFlag(
      'stats',
      abbr: 's',
      negatable: false,
      help: 'Показати статистику каталогу',
    );

  try {
    final options = parser.parse(arguments);

    if (options.flag('help')) {
      print('=== Каталог фільмів ===');
      print(parser.usage);
      return;
    }

    final filePath = options.option('file') ?? 'data/movies.json';

    final minRating = double.tryParse(options.option('min-rating') ?? '0');

    if (minRating == null ||
        !minRating.isFinite ||
        minRating < 0 ||
        minRating > 10) {
      throw const FormatException('Рейтинг повинен бути числом від 0 до 10.');
    }

    final storage = MovieStorage();
    final movies = await storage.loadJson(filePath);

    final filtered = movies
        .where((movie) => movie.rating >= minRating)
        .toList();

    print('=== Каталог фільмів ===');
    print('Файл: $filePath');
    print('Мінімальний рейтинг: $minRating');
    print('Знайдено фільмів: ${filtered.length}');
    print('');

    for (final movie in filtered) {
      print(movie);
    }

    if (options.flag('stats')) {
      print('\n--- Статистика ---');
      print('Кількість фільмів: ${filtered.length}');

      if (filtered.isNotEmpty) {
        print(
          'Середній рейтинг: '
          '${averageRating(filtered).toStringAsFixed(2)}',
        );
      } else {
        print('Немає даних для обчислення статистики.');
      }
    }
  } on FormatException catch (error) {
    stderr.writeln('Помилка: ${error.message}');
    exitCode = 1;
  } on FileSystemException catch (error) {
    stderr.writeln('Файлова помилка: ${error.message}');
    exitCode = 1;
  }
}
