import 'movie.dart';
import 'statistics.dart';

export 'movie.dart';
export 'genre.dart';
export 'src/movie_cli.dart';
export 'src/movie_json.dart';
export 'src/movie_storage.dart';
export 'src/movie_api.dart';
export 'src/tvmaze_show.dart';
export 'src/movie_server.dart';

/// Список фільмів каталогу.
const List<String> movieData = [
  'Inception;Christopher Nolan;2010;148;Sci-Fi;8.8',
  'Titanic;James Cameron;1997;195;Drama;7.9',
  'Avatar;James Cameron;2009;162;Sci-Fi;7.8',
  'Interstellar;Christopher Nolan;2014;169;Sci-Fi;8.7',
  'The Matrix;Lana Wachowski;1999;136;Action;8.7',
  'Gladiator;Ridley Scott;2000;155;Action;8.5',
  'Joker;Todd Phillips;2019;122;Drama;8.4',
  'The Dark Knight;Christopher Nolan;2008;152;Action;9.0',
  'Forrest Gump;Robert Zemeckis;1994;142;Drama;8.8',
  'Shrek;Andrew Adamson;2001;90;Animation;7.9',
  'Up;Pete Docter;2009;96;Animation;8.3',
  'Coco;Lee Unkrich;2017;105;Animation;8.4',

  // Три некоректні записи.
  'Frozen;Chris Buck;2013;102;Animation',
  'Dune;Denis Villeneuve;unknown;155;Sci-Fi;8.0',
  'Cars;John Lasseter;2006;abc;Animation;7.2',
];

/// Перетворює рядок на об'єкт фільму.
Movie? parseMovie(String line) {
  try {
    return Movie.fromCsv(line);
  } on FormatException {
    return null;
  }
}

/// Перевіряє коректність даних фільму.
List<String> validateMovie(Movie movie) {
  final errors = <String>[];

  if (movie.year < 1888 || movie.year > DateTime.now().year) {
    errors.add('Некоректний рік випуску');
  }

  if (movie.duration <= 0 || movie.duration > 600) {
    errors.add('Некоректна тривалість');
  }

  if (!movie.rating.isFinite || movie.rating < 0 || movie.rating > 10) {
    errors.add('Рейтинг має бути від 0 до 10');
  }

  return errors;
}

/// Обчислює середній рейтинг.
double averageRating(List<Movie> movies) {
  return calculateStatistics(movies).averageRating;
}

/// Обчислює загальну тривалість.
int totalDuration(List<Movie> movies) {
  return calculateStatistics(movies).totalDuration;
}

/// Фільтрує фільми за мінімальним рейтингом.
List<Movie> filterByRating(List<Movie> movies, double minRating) {
  return movies.where((movie) => movie.rating >= minRating).toList();
}

/// Групує фільми за жанрами.
Map<String, List<Movie>> groupByGenre(List<Movie> movies) {
  final groups = <String, List<Movie>>{};

  for (final movie in movies) {
    groups.putIfAbsent(movie.genre.csvName, () => <Movie>[]).add(movie);
  }

  return groups;
}

/// Сортує фільми за рейтингом, а потім за роком випуску.
List<Movie> sortMovies(List<Movie> movies, {bool ascending = false}) {
  final sorted = [...movies];

  sorted.sort((a, b) {
    final ratingComparison = a.rating.compareTo(b.rating);

    if (ratingComparison != 0) {
      return ascending ? ratingComparison : -ratingComparison;
    }

    final yearComparison = a.year.compareTo(b.year);
    return ascending ? yearComparison : -yearComparison;
  });

  return sorted;
}

/// Обчислює кількість повних років від виходу фільму.
int movieAge(Movie movie) {
  return movie.age < 0 ? 0 : movie.age;
}

/// Замінює роки в тексті на XXXX.
String maskYears(String text) {
  final pattern = RegExp(r'(?<year>\b(?:19|20)\d{2}\b)');

  return text.replaceAllMapped(pattern, (match) {
    final year = (match as RegExpMatch).namedGroup('year');

    return year == null ? match.group(0) ?? '' : 'XXXX';
  });
}

/// Створює лічильник фільмів за допомогою замикання.
int Function() createMovieCounter() {
  var count = 0;

  return () {
    count++;
    return count;
  };
}

/// Формує текстовий звіт про каталог фільмів.
String buildMovieReport(
  List<Movie> movies, {
  String title = 'Статистика каталогу фільмів',
  bool showDetails = true,
}) {
  final buffer = StringBuffer();

  final (:count, :averageRating, :totalDuration, highlyRatedCount: _) =
      calculateStatistics(movies);

  buffer.writeln(title);
  buffer.writeln('Кількість фільмів: $count');
  buffer.writeln('Середній рейтинг: ${averageRating.toStringAsFixed(2)}');
  buffer.writeln('Загальна тривалість: $totalDuration хвилин');

  if (showDetails) {
    for (final movie in movies) {
      buffer.writeln('${movie.title} (${movie.year})');
    }
  }

  return buffer.toString();
}
