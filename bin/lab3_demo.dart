import 'package:movie_catalog/async_repository.dart';
import 'package:movie_catalog/movie.dart';

/// Демонстрація асинхронної роботи каталогу.
Future<void> main() async {
  final repository = AsyncRepository<Movie>();

  final movie = Movie.fromCsv(
    'Inception;Christopher Nolan;2010;148;Sci-Fi;8.8',
  );

  print('=== Лабораторна робота №3 ===');

  print('\n--- Асинхронне сховище ---');

  await repository.save(movie);

  final loaded = await repository.load(movie.id);
  print('Завантажений фільм: $loaded');

  final movies = await repository.loadAll();
  print('Кількість фільмів: ${movies.length}');

  final removed = await repository.remove(movie.id);
  print('Фільм видалено: $removed');

  final missing = await repository.load(movie.id);
  print('Пошук після видалення: $missing');

  print('\n--- Послідовне та паралельне виконання ---');

  final movie1 = Movie.fromCsv(
    'Inception;Christopher Nolan;2010;148;Sci-Fi;8.8',
  );

  final movie2 = Movie.fromCsv(
    'Interstellar;Christopher Nolan;2014;169;Sci-Fi;8.7',
  );

  final movie3 = Movie.fromCsv('The Matrix;Lana Wachowski;1999;136;Sci-Fi;8.7');

  final stopwatch = Stopwatch()..start();

  await repository.save(movie1);
  await repository.save(movie2);
  await repository.save(movie3);

  stopwatch.stop();

  final sequentialTime = stopwatch.elapsedMilliseconds;
  print('Послідовне виконання: $sequentialTime мс');

  stopwatch
    ..reset()
    ..start();

  await Future.wait<void>([
    repository.save(movie1),
    repository.save(movie2),
    repository.save(movie3),
  ]);

  stopwatch.stop();

  final parallelTime = stopwatch.elapsedMilliseconds;
  print('Паралельне виконання: $parallelTime мс');

  if (parallelTime > 0) {
    final speedup = sequentialTime / parallelTime;
    print('Прискорення: ${speedup.toStringAsFixed(2)} раза');
  }

  final allMovies = await repository.loadAll();

  print('\nФільми у сховищі:');

  for (final item in allMovies) {
    print(item);
  }

  print('\n--- Обробка асинхронних помилок ---');

  try {
    await Future<void>.delayed(
      const Duration(milliseconds: 300),
      () => throw StateError('Помилка завантаження даних'),
    );
  } on StateError catch (error) {
    print('Перехоплено помилку: ${error.message}');
  } finally {
    print('Асинхронну операцію завершено.');
  }
}
