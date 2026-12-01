import 'movie.dart';

/// Обчислює статистичні показники каталогу фільмів.
({int count, double averageRating, int totalDuration, int highlyRatedCount})
calculateStatistics(Iterable<Movie> movies) {
  final items = movies.toList();

  final totalDuration = items.fold<int>(
    0,
    (sum, movie) => sum + movie.duration,
  );

  final totalRating = items.fold<double>(0, (sum, movie) => sum + movie.rating);

  return (
    count: items.length,
    averageRating: items.isEmpty ? 0.0 : totalRating / items.length,
    totalDuration: totalDuration,
    highlyRatedCount: items.where((movie) => movie.isHighlyRated).length,
  );
}
