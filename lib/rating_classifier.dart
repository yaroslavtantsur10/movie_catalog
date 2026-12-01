import 'movie.dart';

/// Визначає категорію фільму за його рейтингом.
String classifyMovie(Movie movie) => switch (movie) {
  Movie(rating: final rating) when rating >= 8.5 => 'Високий рейтинг',
  Movie(rating: final rating) when rating >= 7.0 => 'Хороший рейтинг',
  _ => 'Низький рейтинг',
};
