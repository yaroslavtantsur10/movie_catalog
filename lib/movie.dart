/// Незмінна модель фільму в каталозі.
class Movie {
  /// Назва фільму.
  final String title;

  /// Режисер фільму.
  final String director;

  /// Рік випуску.
  final int year;

  /// Тривалість у хвилинах.
  final int duration;

  /// Жанр фільму.
  final String genre;

  /// Рейтинг фільму.
  final double rating;

  static final Map<String, Movie> _cache = {};

  /// Створює незмінний об'єкт фільму.
  const Movie({
    required this.title,
    required this.director,
    required this.year,
    required this.duration,
    required this.genre,
    required this.rating,
  });

  /// Створює фільм із рядка даних.
  factory Movie.fromCsv(String line) {
    final parts = line.split(';').map((part) => part.trim()).toList();

    if (parts.length != 6) {
      throw const FormatException('Некоректна кількість полів');
    }

    final year = int.tryParse(parts[2]);
    final duration = int.tryParse(parts[3]);
    final rating = double.tryParse(parts[5]);

    if (parts[0].isEmpty ||
        parts[1].isEmpty ||
        parts[4].isEmpty ||
        year == null ||
        duration == null ||
        rating == null) {
      throw const FormatException('Некоректні дані фільму');
    }

    return Movie(
      title: parts[0],
      director: parts[1],
      year: year,
      duration: duration,
      genre: parts[4],
      rating: rating,
    );
  }

  /// Повертає наявний або створює новий об'єкт фільму.
  factory Movie.cached(String line) {
    return _cache.putIfAbsent(line, () => Movie.fromCsv(line));
  }

  /// Повертає вік фільму в роках.
  int get age => DateTime.now().year - year;

  /// Повертає тривалість фільму в годинах.
  double get durationInHours => duration / 60;

  /// Визначає, чи має фільм високий рейтинг.
  bool get isHighlyRated => rating >= 8.5;

  @override
  String toString() {
    return '$title ($year) — $rating/10';
  }
}
