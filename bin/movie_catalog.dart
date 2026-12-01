import 'package:movie_catalog/movie_catalog.dart';
import 'package:movie_catalog/rating_classifier.dart';
import 'package:movie_catalog/repository.dart';
import 'package:movie_catalog/statistics.dart';

/// Запускає консольний каталог фільмів.
void main() {
  print('КАТАЛОГ ФІЛЬМІВ');

  final repository = Repository<Movie>();
  var validCount = 0;
  var errorCount = 0;

  for (final line in movieData) {
    final movie = parseMovie(line);

    if (movie == null) {
      print('Помилка в записі: $line');
      errorCount++;
    } else {
      final errors = validateMovie(movie);

      if (errors.isNotEmpty) {
        print('Некоректні дані: ${movie.title}');

        for (final error in errors) {
          print('  - $error');
        }

        errorCount++;
      } else {
        print(movie);
        validCount++;
        repository.add(movie);
      }
    }
  }

  final movies = repository.all;

  print('\nРЕЗУЛЬТАТ');
  print('Усього записів: ${movieData.length}');
  print('Успішно оброблено: $validCount');
  print('Помилок: $errorCount');

  final (:count, :averageRating, :totalDuration, :highlyRatedCount) =
      calculateStatistics(movies);

  print('\nСТАТИСТИКА');
  print('Кількість фільмів: $count');
  print('Середній рейтинг: ${averageRating.toStringAsFixed(2)}');
  print('Загальна тривалість: $totalDuration хвилин');
  print('Фільмів із рейтингом від 8.5: $highlyRatedCount');

  print('\nФІЛЬМИ З ВИСОКИМ РЕЙТИНГОМ');

  for (final movie in filterByRating(movies, 8.5)) {
    print(movie);
  }

  print('\nФІЛЬМИ ЗА ЖАНРАМИ');

  final groups = groupByGenre(movies);

  for (final entry in groups.entries) {
    print('${entry.key}: ${entry.value.length} фільми');
  }

  print('\nСОРТУВАННЯ ЗА РЕЙТИНГОМ');

  final sortedMovies = sortMovies(movies);

  for (final movie in sortedMovies) {
    print('${movie.title} — ${movie.rating}/10 (${movie.year})');
  }

  print('\nВІК ФІЛЬМІВ');

  for (final movie in movies) {
    print('${movie.title}: ${movieAge(movie)} років');
  }

  print('\nКЛАСИФІКАЦІЯ ЗА РЕЙТИНГОМ');

  for (final movie in movies) {
    print('${movie.title}: ${classifyMovie(movie)}');
  }

  print('\nМАСКУВАННЯ РОКУ');

  const example = 'Inception вийшов у 2010 році, а Avatar у 2009 році.';

  print('Початковий текст: $example');
  print('Після заміни: ${maskYears(example)}');

  print('\nЛІЧИЛЬНИК ФІЛЬМІВ');

  final nextMovie = createMovieCounter();

  for (final movie in movies.take(3)) {
    print('${nextMovie()}. ${movie.title}');
  }

  print('\nФОРМУВАННЯ ЗВІТУ');

  final report = buildMovieReport(
    movies,
    title: 'Статистика каталогу фільмів',
    showDetails: false,
  );

  print(report);
}
