import 'movie.dart';

/// Потокове завантаження фільмів.
class MovieStream {
  /// Повертає потік фільмів із заданою затримкою.
  Stream<Movie> loadMovies(
    List<Movie> movies, {
    Duration delay = const Duration(milliseconds: 300),
  }) async* {
    for (final movie in movies) {
      await Future<void>.delayed(delay);
      yield movie;
    }
  }

  /// Фільтрує потік фільмів за мінімальним рейтингом.
  Stream<Movie> filterByRating(Stream<Movie> movies, double minRating) {
    return movies.where((movie) => movie.rating >= minRating);
  }
}
