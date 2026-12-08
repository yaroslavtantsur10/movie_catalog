import 'package:movie_catalog/isolate_statistics.dart';
import 'package:movie_catalog/movie.dart';

/// Демонстрація обчислень в окремому ізоляті.
Future<void> main() async {
  final movies = [
    Movie.fromCsv('Inception;Christopher Nolan;2010;148;Sci-Fi;8.8'),
    Movie.fromCsv('Interstellar;Christopher Nolan;2014;169;Sci-Fi;8.7'),
    Movie.fromCsv('The Matrix;Lana Wachowski;1999;136;Sci-Fi;8.7'),
    Movie.fromCsv('Tenet;Christopher Nolan;2020;150;Sci-Fi;7.3'),
  ];

  final statistics = IsolateStatistics();

  print('=== Обчислення статистики в ізоляті ===');

  final stopwatch = Stopwatch()..start();

  final pendingResult = statistics.calculate(movies);

  print('Обчислення запущено.');
  print('Основний ізолят продовжує роботу.');

  final result = await pendingResult;

  stopwatch.stop();

  print('\nРезультати обчислення:');
  print('Кількість фільмів: ${result['count']}');
  print('Середній рейтинг: ${result['average']}');
  print('Мінімальний рейтинг: ${result['min']}');
  print('Максимальний рейтинг: ${result['max']}');

  print('Час виконання: ${stopwatch.elapsedMilliseconds} мс');

  print('Обчислення завершено.');
}
