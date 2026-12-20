import 'dart:io';

import 'package:args/args.dart';

import '../movie.dart';
import '../statistics.dart';
import 'movie_storage.dart';

/// Консольний інтерфейс каталогу фільмів.
class MovieCli {
  final MovieStorage _storage;

  MovieCli({MovieStorage? storage}) : _storage = storage ?? MovieStorage();
  ArgParser _commandParser() {
    return ArgParser()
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
      );
  }

  /// Виконує команду та повертає код завершення.
  Future<int> run(List<String> arguments) async {
    final parser = ArgParser()
      ..addFlag('help', abbr: 'h', negatable: false)
      ..addCommand('list', _commandParser())
      ..addCommand('stats', _commandParser());

    try {
      final options = parser.parse(arguments);
      final command = options.command;

      if (options.flag('help') || arguments.isEmpty) {
        print('=== Каталог фільмів ===');
        print('Команди:');
        print('  list  - список фільмів');
        print('  stats - статистика каталогу');
        print('Довідка: list --help або stats --help');
        return 0;
      }

      if (command == null ||
          options.rest.isNotEmpty ||
          command.rest.isNotEmpty) {
        throw const FormatException('Некоректна команда.');
      }

      if (command.flag('help')) {
        print('Команда: ${command.name}');
        print(parser.commands[command.name]?.usage ?? '');
        return 0;
      }

      final filePath = command.option('file') ?? 'data/movies.json';

      final minRating = double.tryParse(command.option('min-rating') ?? '0');

      if (minRating == null ||
          !minRating.isFinite ||
          minRating < 0 ||
          minRating > 10) {
        throw const FormatException('Рейтинг повинен бути числом від 0 до 10.');
      }

      final movies = await _storage.loadJson(filePath);
      final filtered = movies
          .where((movie) => movie.rating >= minRating)
          .toList();

      print('=== Каталог фільмів ===');
      print('Файл: $filePath');
      print('Мінімальний рейтинг: $minRating');

      switch (command.name) {
        case 'list':
          _list(filtered);
          break;
        case 'stats':
          _stats(filtered);
          break;
      }

      return 0;
    } on FormatException catch (error) {
      stderr.writeln('Помилка: ${error.message}');
      return 1;
    } on FileSystemException catch (error) {
      stderr.writeln('Файлова помилка: ${error.message}');
      return 1;
    }
  }

  void _list(List<Movie> movies) {
    print('Знайдено фільмів: ${movies.length}');
    for (final movie in movies) {
      print(movie);
    }
  }

  void _stats(List<Movie> movies) {
    print('=== Статистика ===');
    print('Кількість фільмів: ${movies.length}');

    if (movies.isEmpty) {
      print('Немає даних для обчислення статистики.');
      return;
    }

    print(
      'Середній рейтинг: '
      '${calculateStatistics(movies).averageRating.toStringAsFixed(2)}',
    );

    final duration = movies.fold<int>(0, (sum, movie) => sum + movie.duration);

    print('Загальна тривалість: $duration хв');
  }
}
