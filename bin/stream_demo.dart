import 'package:movie_catalog/movie.dart';
import 'package:movie_catalog/movie_stream.dart';

/// Демонстрація потокового завантаження фільмів.
Future<void> main() async {
  final movieStream = MovieStream();

  final movies = [
    Movie.fromCsv('Inception;Christopher Nolan;2010;148;Sci-Fi;8.8'),
    Movie.fromCsv('Interstellar;Christopher Nolan;2014;169;Sci-Fi;8.7'),
    Movie.fromCsv('The Matrix;Lana Wachowski;1999;136;Sci-Fi;8.7'),
    Movie.fromCsv('Tenet;Christopher Nolan;2020;150;Sci-Fi;7.3'),
  ];

  print('=== Потокове завантаження фільмів ===');

  await for (final movie in movieStream.loadMovies(movies)) {
    print('Отримано фільм: $movie');
  }

  print('Потокове завантаження завершено.');

  print('\n=== Фільми з рейтингом від 8.5 ===');

  final filteredStream = movieStream.filterByRating(
    movieStream.loadMovies(movies),
    8.5,
  );

  await for (final movie in filteredStream) {
    print(movie);
  }

  print('Фільтрацію потоку завершено.');
}
