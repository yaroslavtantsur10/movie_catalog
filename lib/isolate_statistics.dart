import 'dart:isolate';

import 'movie.dart';

/// Статистика каталогу фільмів.
class IsolateStatistics {
  /// Обчислює статистику в окремому ізоляті.
  Future<Map<String, double>> calculate(List<Movie> movies) async {
    final ratings = movies.map((movie) => movie.rating).toList();

    return Isolate.run(() => calculateRatings(ratings));
  }

  /// Обчислює кількість, середній, мінімальний
  /// та максимальний рейтинг фільмів.
  static Map<String, double> calculateRatings(List<double> ratings) {
    if (ratings.isEmpty) {
      return {'count': 0, 'average': 0, 'min': 0, 'max': 0};
    }

    var sum = 0.0;
    var min = ratings.first;
    var max = ratings.first;

    for (final rating in ratings) {
      sum += rating;

      if (rating < min) {
        min = rating;
      }

      if (rating > max) {
        max = rating;
      }
    }

    return {
      'count': ratings.length.toDouble(),
      'average': sum / ratings.length,
      'min': min,
      'max': max,
    };
  }
}
