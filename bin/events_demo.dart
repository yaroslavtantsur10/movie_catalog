import 'package:movie_catalog/async_repository.dart';
import 'package:movie_catalog/catalog_events.dart';
import 'package:movie_catalog/movie.dart';

/// Демонстрація потоку подій каталогу.
Future<void> main() async {
  final repository = AsyncRepository<Movie>();
  final events = CatalogEvents();

  print('=== Потік подій каталогу ===');

  final subscription1 = events.stream.listen((event) {
    print('Підписник 1: $event');
  });

  final subscription2 = events.stream.listen((event) {
    print('Підписник 2: $event');
  });

  final movie = Movie.fromCsv(
    'Inception;Christopher Nolan;2010;148;Sci-Fi;8.8',
  );

  final updatedMovie = Movie.fromCsv(
    'Inception;Christopher Nolan;2010;148;Sci-Fi;9.0',
  );

  await repository.save(movie);
  events.added(movie);

  await repository.save(updatedMovie);
  events.updated(updatedMovie);

  await repository.remove(updatedMovie.id);
  events.removed(updatedMovie);

  await events.close();

  await subscription1.cancel();
  await subscription2.cancel();

  print('Потік подій закрито.');
  print('Підписки скасовано.');
}
