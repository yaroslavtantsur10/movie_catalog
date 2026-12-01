import 'package:movie_catalog/genre.dart';
import 'package:movie_catalog/movie.dart';
import 'package:movie_catalog/rating_classifier.dart';
import 'package:movie_catalog/repository.dart';
import 'package:movie_catalog/statistics.dart';
import 'package:test/test.dart';

void main() {
  const data = 'Inception;Christopher Nolan;2010;148;Sci-Fi;8.8';

  group('Перевірка об’єктної моделі', () {
    test('Кешування об’єктів', () {
      expect(identical(Movie.cached(data), Movie.cached(data)), isTrue);
    });

    test('Рівність об’єктів', () {
      final first = Movie.fromCsv(data);
      final second = Movie.fromCsv(data);

      expect(first, equals(second));
      expect(first.hashCode, equals(second.hashCode));
      expect({first, second}.length, equals(1));
    });

    test('Визначення жанру', () {
      final movie = Movie.fromCsv(data);

      expect(movie.genre, equals(Genre.sciFi));
    });

    test('Робота узагальненого сховища', () {
      final repository = Repository<Movie>();
      final movie = Movie.fromCsv(data);

      repository.add(movie);

      expect(repository.count, equals(1));
      expect(repository.findById(movie.id), equals(movie));
      expect(repository.remove(movie.id), isTrue);
      expect(repository.count, equals(0));
    });

    test('Обчислення статистики', () {
      final movie = Movie.fromCsv(data);
      final statistics = calculateStatistics([movie]);

      expect(statistics.count, equals(1));
      expect(statistics.averageRating, equals(8.8));
      expect(statistics.totalDuration, equals(148));
      expect(statistics.highlyRatedCount, equals(1));
    });

    test('Класифікація за рейтингом', () {
      final movie = Movie.fromCsv(data);

      expect(classifyMovie(movie), equals('Високий рейтинг'));
    });
  });
}
