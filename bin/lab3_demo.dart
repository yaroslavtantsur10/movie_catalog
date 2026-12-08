import 'package:movie_catalog/async_repository.dart';
import 'package:movie_catalog/movie.dart';

/// Демонстрація асинхронної роботи каталогу.
Future<void> main() async {
  final repository = AsyncRepository<Movie>();

  final movie = Movie.fromCsv(
    'Inception;Christopher Nolan;2010;148;Sci-Fi;8.8',
  );

  print('=== Лабораторна робота №3 ===');

  print('\nЗбереження фільму...');
  await repository.save(movie);

  final loaded = await repository.load(movie.id);
  print('Завантажений фільм: $loaded');

  final movies = await repository.loadAll();
  print('Кількість фільмів: ${movies.length}');

  final removed = await repository.remove(movie.id);
  print('Фільм видалено: $removed');

  final missing = await repository.load(movie.id);
  print('Пошук після видалення: $missing');
}
