import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../movie_catalog.dart';

/// REST API для керування каталогом фільмів.
class MovieServer {
  final Map<String, Movie> _movies = {};
  final MovieStorage _storage = MovieStorage();
  final String? filePath;

  Future<void> _pending = Future<void>.value();

  /// Створює сервер із початковим каталогом.
  MovieServer(List<Movie> movies, {this.filePath}) {
    for (final movie in movies) {
      _movies[movie.id] = movie;
    }
  }

  /// Формує маршрути HTTP-сервісу.
  Handler get handler {
    final router = Router()
      ..get('/', _home)
      ..get('/movies', _getMovies)
      ..get('/movies/<id>', _getMovie)
      ..post('/movies', _addMovie)
      ..put('/movies/<id>', _updateMovie)
      ..delete('/movies/<id>', _deleteMovie);

    return router.call;
  }

  Future<Response> _write(Future<Response> Function() action) {
    final result = _pending.then((_) => action());

    _pending = result.then<void>(
      (_) {},
      onError: (Object error, StackTrace stack) {},
    );

    return result;
  }

  Future<void> _save(Map<String, Movie> movies) async {
    final path = filePath;

    if (path != null) {
      await _storage.saveJson(path, movies.values.toList());
    }

    _movies
      ..clear()
      ..addAll(movies);
  }

  Response _json(Object data, {int status = 200}) {
    return Response(
      status,
      body: jsonEncode(data),
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  }

  Response _home(Request request) {
    return _json({
      'service': 'Movie Catalog API',
      'version': '1.0.0',
      'status': 'running',
    });
  }

  Response _getMovies(Request request) {
    final rawRating = request.url.queryParameters['minRating'];
    final minRating = double.tryParse(rawRating ?? '0');

    if (minRating == null ||
        !minRating.isFinite ||
        minRating < 0 ||
        minRating > 10) {
      return _json({
        'error': 'minRating повинен бути числом від 0 до 10',
      }, status: 400);
    }

    final movies = _movies.values
        .where((movie) => movie.rating >= minRating)
        .map(MovieJson.toJson)
        .toList();

    return _json(movies);
  }

  Response _getMovie(Request request, String id) {
    final decodedId = request.url.pathSegments.last;
    final movie = _movies[decodedId];

    if (movie == null) {
      return _json({'error': 'Фільм не знайдено'}, status: 404);
    }

    return _json(MovieJson.toJson(movie));
  }

  Future<Movie> _readMovie(Request request) async {
    final body = await request.readAsString();
    final Object? data = jsonDecode(body);

    if (data is! Map<String, Object?>) {
      throw const FormatException('Очікується об’єкт JSON');
    }

    return MovieJson.fromJson(data);
  }

  Future<Response> _addMovie(Request request) {
    return _write(() async {
      try {
        final movie = await _readMovie(request);

        if (_movies.containsKey(movie.id)) {
          return _json({'error': 'Фільм уже існує'}, status: 409);
        }

        final next = Map<String, Movie>.of(_movies);
        next[movie.id] = movie;

        await _save(next);

        return _json({
          'id': movie.id,
          'movie': MovieJson.toJson(movie),
        }, status: 201);
      } on FormatException catch (error) {
        return _json({'error': error.message}, status: 400);
      } on ArgumentError catch (error) {
        return _json({'error': error.toString()}, status: 400);
      } on FileSystemException {
        return _json({'error': 'Помилка збереження каталогу'}, status: 500);
      }
    });
  }

  Future<Response> _updateMovie(Request request, String id) {
    return _write(() async {
      final decodedId = request.url.pathSegments.last;

      if (!_movies.containsKey(decodedId)) {
        return _json({'error': 'Фільм не знайдено'}, status: 404);
      }

      try {
        final movie = await _readMovie(request);

        if (movie.id != decodedId && _movies.containsKey(movie.id)) {
          return _json({'error': 'Фільм уже існує'}, status: 409);
        }

        final next = Map<String, Movie>.of(_movies);

        next.remove(decodedId);
        next[movie.id] = movie;

        await _save(next);

        return _json({'id': movie.id, 'movie': MovieJson.toJson(movie)});
      } on FormatException catch (error) {
        return _json({'error': error.message}, status: 400);
      } on ArgumentError catch (error) {
        return _json({'error': error.toString()}, status: 400);
      } on FileSystemException {
        return _json({'error': 'Помилка збереження каталогу'}, status: 500);
      }
    });
  }

  Future<Response> _deleteMovie(Request request, String id) {
    return _write(() async {
      final decodedId = request.url.pathSegments.last;

      final next = Map<String, Movie>.of(_movies);
      final removed = next.remove(decodedId);

      if (removed == null) {
        return _json({'error': 'Фільм не знайдено'}, status: 404);
      }

      try {
        await _save(next);
        return Response(204);
      } on FileSystemException {
        return _json({'error': 'Помилка збереження каталогу'}, status: 500);
      }
    });
  }
}
