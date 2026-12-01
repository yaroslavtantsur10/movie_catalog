import 'package:movie_catalog/catalog_item.dart';
import 'package:movie_catalog/extensions.dart';
import 'package:movie_catalog/genre.dart';
import 'package:movie_catalog/movie.dart';
import 'package:movie_catalog/rating_classifier.dart';
import 'package:movie_catalog/repository.dart';
import 'package:movie_catalog/statistics.dart';

void main() {
  const data = 'Inception;Christopher Nolan;2010;148;Sci-Fi;8.8';

  final movie = Movie.fromCsv(data);

  print('СТВОРЕННЯ ОБ’ЄКТА ФІЛЬМУ');
  print(movie);
  print('Режисер: ${movie.director}');
  print('Вік фільму: ${movie.age} років');
  print('Тривалість: ${movie.durationInHours.toStringAsFixed(2)} год');
  print('Високий рейтинг: ${movie.isHighlyRated}');

  final first = Movie.cached(data);
  final second = Movie.cached(data);

  print('\nПЕРЕВІРКА КЕШУВАННЯ');
  print('Один і той самий об’єкт: ${identical(first, second)}');

  final movie1 = Movie.fromCsv(data);
  final movie2 = Movie.fromCsv(data);

  final movies = <Movie>{movie1, movie2};

  print('\nПЕРЕВІРКА РІВНОСТІ ОБ’ЄКТІВ');
  print('Однакові екземпляри: ${identical(movie1, movie2)}');
  print('Рівність за значенням: ${movie1 == movie2}');
  print('Однакові hashCode: ${movie1.hashCode == movie2.hashCode}');
  print('Кількість елементів у Set: ${movies.length}');

  const items = <CatalogItem>[
    FeatureFilm('Inception'),
    AnimatedFilm('Shrek'),
    DocumentaryFilm('Planet Earth'),
    ShortFilm('The Present'),
  ];

  print('\nІЄРАРХІЯ КЛАСІВ ТА ПОЛІМОРФІЗМ');

  for (final item in items) {
    print(item.describe());
  }

  print('\nВИЗНАЧЕННЯ КАТЕГОРІЇ ЧЕРЕЗ SWITCH');

  for (final item in items) {
    print('${item.title}: ${getCategory(item)}');
  }

  const feature = FeatureFilm('Inception');
  const animated = AnimatedFilm('Shrek');

  print('\nПЕРЕВІРКА ДОМІШКИ MIXIN');
  print('Художній фільм: ${feature.formattedTitle}');
  print('Анімаційний фільм: ${animated.formattedTitle}');

  const invalidData = 'Frozen;Chris Buck;2013;102;Animation';

  print('\nПЕРЕВІРКА МЕТОДІВ РОЗШИРЕННЯ');
  print('Кількість полів коректного рядка: ${data.csvFieldCount}');
  print('Коректний формат: ${data.hasValidMovieFormat()}');
  print('Кількість полів помилкового рядка: ${invalidData.csvFieldCount}');
  print('Коректний формат: ${invalidData.hasValidMovieFormat()}');

  final repository = Repository<Movie>();

  final titanic = Movie.fromCsv('Titanic;James Cameron;1997;194;Drama;7.9');

  final interstellar = Movie.fromCsv(
    'Interstellar;Christopher Nolan;2014;169;Sci-Fi;8.7',
  );

  repository.add(movie);
  repository.add(titanic);
  repository.add(interstellar);

  print('\nПЕРЕВІРКА УЗАГАЛЬНЕНОГО СХОВИЩА');
  print('Кількість фільмів: ${repository.count}');
  print('Пошук за ID: ${repository.findById(movie.id)}');

  print('Фільми з високим рейтингом:');

  for (final item in repository.where((m) => m.isHighlyRated)) {
    print(item);
  }

  print('Видалення Titanic: ${repository.remove(titanic.id)}');
  print('Кількість після видалення: ${repository.count}');

  print('\nПЕРЕВІРКА ПЕРЕЛІЧЕННЯ ENUM');

  for (final genre in Genre.values) {
    print(genre.describe());
  }

  print('Жанр фільму ${movie.title}: ${movie.genre.ukrainianName}');

  print('Фільми жанру Sci-Fi:');

  for (final item in repository.where((m) => m.genre == Genre.sciFi)) {
    print(item);
  }

  repository.add(titanic);

  final (:count, :averageRating, :totalDuration, :highlyRatedCount) =
      calculateStatistics(repository.all);

  print('\nПЕРЕВІРКА RECORD ТА ДЕСТРУКТУРИЗАЦІЇ');
  print('Кількість фільмів: $count');
  print('Середній рейтинг: ${averageRating.toStringAsFixed(2)}');
  print('Загальна тривалість: $totalDuration хв');
  print('Кількість фільмів з високим рейтингом: $highlyRatedCount');

  const testMovie = Movie(
    title: 'Test Movie',
    director: 'Test Director',
    year: 2020,
    duration: 90,
    genre: Genre.drama,
    rating: 5.5,
  );

  print('\nПЕРЕВІРКА PATTERN MATCHING З WHEN');

  for (final item in [...repository.all, testMovie]) {
    print('${item.title} (${item.rating}): ${classifyMovie(item)}');
  }
}
