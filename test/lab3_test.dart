import 'package:movie_catalog/async_repository.dart';
import 'package:movie_catalog/catalog_events.dart';
import 'package:movie_catalog/isolate_statistics.dart';
import 'package:movie_catalog/movie.dart';
import 'package:movie_catalog/movie_stream.dart';
import 'package:test/test.dart';

void main() {
  final movie = Movie.fromCsv(
    'Inception;Christopher Nolan;2010;148;Sci-Fi;8.8',
  );

  final secondMovie = Movie.fromCsv(
    'Tenet;Christopher Nolan;2020;150;Sci-Fi;7.3',
  );

  group('AsyncRepository', () {
    test('Збереження та завантаження фільму', () async {
      final repository = AsyncRepository<Movie>(delay: Duration.zero);

      await repository.save(movie);

      expect(await repository.load(movie.id), movie);
    });

    test('Пошук відсутнього фільму', () async {
      final repository = AsyncRepository<Movie>(delay: Duration.zero);

      expect(await repository.load('unknown'), isNull);
    });

    test('Видалення фільму', () async {
      final repository = AsyncRepository<Movie>(delay: Duration.zero);

      await repository.save(movie);

      expect(await repository.remove(movie.id), isTrue);
      expect(await repository.load(movie.id), isNull);
    });

    test('Видалення відсутнього фільму', () async {
      final repository = AsyncRepository<Movie>(delay: Duration.zero);

      expect(await repository.remove('unknown'), isFalse);
    });

    test('Одночасне збереження фільмів', () async {
      final repository = AsyncRepository<Movie>(delay: Duration.zero);

      await Future.wait<void>([
        repository.save(movie),
        repository.save(secondMovie),
      ]);

      expect(await repository.loadAll(), hasLength(2));
    });
  });

  group('MovieStream', () {
    test('Потокове завантаження фільмів', () async {
      final stream = MovieStream();

      final result = await stream.loadMovies([
        movie,
        secondMovie,
      ], delay: Duration.zero).toList();

      expect(result, [movie, secondMovie]);
    });

    test('Фільтрація за рейтингом', () async {
      final stream = MovieStream();

      final result = await stream
          .filterByRating(
            stream.loadMovies([movie, secondMovie], delay: Duration.zero),
            8.5,
          )
          .toList();

      expect(result, [movie]);
    });

    test('Порожній потік', () async {
      final stream = MovieStream();

      final result = await stream.loadMovies([], delay: Duration.zero).toList();

      expect(result, isEmpty);
    });
  });

  group('CatalogEvents', () {
    test('Отримання подій каталогу', () async {
      final events = CatalogEvents();

      final result = events.stream.toList();

      events.added(movie);
      events.updated(movie);
      events.removed(movie);

      await events.close();

      final received = await result;

      expect(received.map((event) => event.type).toList(), [
        CatalogEventType.added,
        CatalogEventType.updated,
        CatalogEventType.removed,
      ]);
    });

    test('Два підписники отримують події', () async {
      final events = CatalogEvents();

      final first = events.stream.toList();
      final second = events.stream.toList();

      events.added(movie);

      await events.close();

      expect(await first, hasLength(1));
      expect(await second, hasLength(1));
    });
  });

  group('IsolateStatistics', () {
    test('Обчислення статистики в ізоляті', () async {
      final statistics = IsolateStatistics();

      final result = await statistics.calculate([movie, secondMovie]);

      expect(result['count'], 2.0);
      expect(result['average'], closeTo(8.05, 0.001));
      expect(result['min'], 7.3);
      expect(result['max'], 8.8);
    });

    test('Статистика порожнього каталогу', () async {
      final statistics = IsolateStatistics();

      final result = await statistics.calculate([]);

      expect(result['count'], 0.0);
      expect(result['average'], 0.0);
      expect(result['min'], 0.0);
      expect(result['max'], 0.0);
    });
  });
}
