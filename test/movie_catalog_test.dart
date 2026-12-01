import 'package:movie_catalog/movie_catalog.dart';
import 'package:test/test.dart';

void main() {
  final movies = movieData
      .map(parseMovie)
      .whereType<Movie>()
      .where((movie) => validateMovie(movie).isEmpty)
      .toList();

  test('Кількість початкових записів', () {
    expect(movieData.length, 15);
  });

  test('Кількість коректних фільмів', () {
    expect(movies.length, 12);
  });

  test('Правильне зчитування фільму', () {
    final movie = parseMovie(movieData[0]);

    expect(movie?.title, 'Inception');
    expect(movie?.year, 2010);
  });

  test('Некоректний запис повертає null', () {
    expect(parseMovie(movieData[12]), isNull);
  });

  test('Перевірка некоректного рейтингу', () {
    final movie = parseMovie('Test;Director;2020;120;Drama;15.0');

    if (movie == null) {
      fail('Не вдалося зчитати дані фільму');
    }

    expect(validateMovie(movie), isNotEmpty);
  });

  test('Фільтрація за рейтингом', () {
    final filtered = filterByRating(movies, 8.5);

    expect(filtered.length, 6);
  });

  test('Групування за жанрами', () {
    final groups = groupByGenre(movies);

    expect(groups.length, 4);
    expect(groups['Sci-Fi']?.length, 3);
    expect(groups['Drama']?.length, 3);
    expect(groups['Action']?.length, 3);
    expect(groups['Animation']?.length, 3);
  });

  test('Сортування за рейтингом', () {
    final sorted = sortMovies(movies);

    expect(sorted.first.title, 'The Dark Knight');
    expect(sorted.last.title, 'Avatar');
  });

  test('Заміна років регулярним виразом', () {
    expect(maskYears('Фільми 2010 і 2009'), 'Фільми XXXX і XXXX');
  });

  test('Формування звіту', () {
    final report = buildMovieReport(
      movies,
      title: 'Тестовий звіт',
      showDetails: false,
    );

    expect(report, contains('Тестовий звіт'));
    expect(report, contains('Кількість фільмів: 12'));
  });

  // Додаткові тести граничних випадків.

  test('Мінімальний допустимий рейтинг', () {
    final movie = parseMovie('Test;Director;2020;120;Drama;0');

    if (movie == null) {
      fail('Не вдалося зчитати дані фільму');
    }

    expect(validateMovie(movie), isEmpty);
  });

  test('Максимальний допустимий рейтинг', () {
    final movie = parseMovie('Test;Director;2020;120;Drama;10');

    if (movie == null) {
      fail('Не вдалося зчитати дані фільму');
    }

    expect(validateMovie(movie), isEmpty);
  });

  test('Від’ємний рейтинг є некоректним', () {
    final movie = parseMovie('Test;Director;2020;120;Drama;-1');

    if (movie == null) {
      fail('Не вдалося зчитати дані фільму');
    }

    expect(validateMovie(movie), isNotEmpty);
  });

  test('Рейтинг NaN є некоректним', () {
    final movie = parseMovie('Test;Director;2020;120;Drama;NaN');

    if (movie == null) {
      fail('Не вдалося зчитати дані фільму');
    }

    expect(validateMovie(movie), isNotEmpty);
  });

  test('Нескінченний рейтинг є некоректним', () {
    final movie = parseMovie('Test;Director;2020;120;Drama;Infinity');

    if (movie == null) {
      fail('Не вдалося зчитати дані фільму');
    }

    expect(validateMovie(movie), isNotEmpty);
  });

  test('Групування порожнього списку', () {
    expect(groupByGenre(<Movie>[]), isEmpty);
  });

  test('Середній рейтинг порожнього списку', () {
    expect(averageRating(<Movie>[]), 0);
  });

  test('Загальна тривалість порожнього списку', () {
    expect(totalDuration(<Movie>[]), 0);
  });

  test('Текст без років залишається незмінним', () {
    const text = 'Каталог фільмів';

    expect(maskYears(text), text);
  });

  test('Заміна років на межах діапазону', () {
    expect(
      maskYears('1899 1900 1999 2000 2099 2100'),
      '1899 XXXX XXXX XXXX XXXX 2100',
    );
  });
}
