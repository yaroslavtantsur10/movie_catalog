import '../movie_catalog.dart';

/// Перетворення об'єктів Movie у формат JSON та навпаки.
class MovieJson {
  /// Перетворює фільм на JSON-сумісну структуру.
  static Map<String, Object> toJson(Movie movie) {
    return {
      'title': movie.title,
      'director': movie.director,
      'year': movie.year,
      'duration': movie.duration,
      'genre': movie.genre.csvName,
      'rating': movie.rating,
    };
  }

  /// Створює об'єкт Movie з JSON-даних.
  static Movie fromJson(Map<String, dynamic> json) {
    final title = json['title'];
    final director = json['director'];
    final year = json['year'];
    final duration = json['duration'];
    final genre = json['genre'];
    final rating = json['rating'];

    if (title is! String ||
        director is! String ||
        year is! int ||
        duration is! int ||
        genre is! String ||
        rating is! num) {
      throw const FormatException('Некоректний формат JSON');
    }

    if (title.trim().isEmpty || director.trim().isEmpty) {
      throw const FormatException('Порожня назва або режисер');
    }

    final movie = Movie(
      title: title,
      director: director,
      year: year,
      duration: duration,
      genre: Genre.fromCsv(genre),
      rating: rating.toDouble(),
    );

    final errors = validateMovie(movie);

    if (errors.isNotEmpty) {
      throw FormatException(errors.join('; '));
    }

    return movie;
  }
}
