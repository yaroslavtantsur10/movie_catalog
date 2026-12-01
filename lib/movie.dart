import 'extensions.dart';
import 'genre.dart';
import 'repository.dart';

/// Незмінна модель фільму в каталозі.
class const Movie({
  /// Назва фільму.
  required final String title,

  /// Режисер фільму.
  required final String director,

  /// Рік випуску.
  required final int year,

  /// Тривалість у хвилинах.
  required final int duration,

  /// Жанр фільму.
  required final Genre genre,

  /// Рейтинг фільму.
  required final double rating,
}) implements Identifiable {
  static final Map<String, Movie> _cache = {};

  /// Створює фільм із рядка даних.
  factory Movie.fromCsv(String line) {
    if (!line.hasValidMovieFormat()) {
      throw const FormatException('Некоректний формат рядка');
    }

    final parts = line.split(';').map((part) => part.trim()).toList();

    final year = int.tryParse(parts[2]);
    final duration = int.tryParse(parts[3]);
    final rating = double.tryParse(parts[5]);

    if (year == null || duration == null || rating == null) {
      throw const FormatException('Некоректні дані фільму');
    }

    return Movie(
      title: parts[0],
      director: parts[1],
      year: year,
      duration: duration,
      genre: Genre.fromCsv(parts[4]),
      rating: rating,
    );
  }

  /// Повертає наявний або створює новий об'єкт фільму.
  factory Movie.cached(String line) {
    return _cache.putIfAbsent(line, () => Movie.fromCsv(line));
  }

  /// Повертає ідентифікатор фільму.
  @override
  String get id => '$title-$year-$director';

  /// Повертає вік фільму в роках.
  int get age => DateTime.now().year - year;

  /// Повертає тривалість фільму в годинах.
  double get durationInHours => duration / 60;

  /// Визначає, чи має фільм високий рейтинг.
  bool get isHighlyRated => rating >= 8.5;

  @override
  bool operator ==(Object other) {
    return other is Movie &&
        title == other.title &&
        director == other.director &&
        year == other.year &&
        duration == other.duration &&
        genre == other.genre &&
        rating == other.rating;
  }

  @override
  int get hashCode =>
      Object.hash(title, director, year, duration, genre, rating);

  @override
  String toString() {
    return '$title ($year) — $rating/10';
  }
}
