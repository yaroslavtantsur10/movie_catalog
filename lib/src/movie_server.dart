import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../movie_catalog.dart';
import 'movie_json.dart';

/// REST API для керування каталогом фільмів.
class MovieServer {
  final Map<String, Movie> _movies = {};

  /// Створює сервер із початковим каталогом.
  MovieServer(List<Movie> movies) {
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
    return _json(_movies.values.map(MovieJson.toJson).toList());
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
    final data = jsonDecode(body);

    if (data is! Map<String, dynamic>) {
      throw const FormatException('Очікується об’єкт JSON');
    }

    return MovieJson.fromJson(data);
  }

  Future<Response> _addMovie(Request request) async {
    try {
      final movie = await _readMovie(request);

      if (_movies.containsKey(movie.id)) {
        return _json({'error': 'Фільм уже існує'}, status: 409);
      }

      _movies[movie.id] = movie;

      return _json({
        'id': movie.id,
        'movie': MovieJson.toJson(movie),
      }, status: 201);
    } on FormatException catch (error) {
      return _json({'error': error.message}, status: 400);
    } on ArgumentError catch (error) {
      return _json({'error': error.toString()}, status: 400);
    }
  }

  Future<Response> _updateMovie(Request request, String id) async {
    final decodedId = request.url.pathSegments.last;

    if (!_movies.containsKey(decodedId)) {
      return _json({'error': 'Фільм не знайдено'}, status: 404);
    }

    try {
      final movie = await _readMovie(request);

      if (movie.id != decodedId && _movies.containsKey(movie.id)) {
        return _json({'error': 'Фільм уже існує'}, status: 409);
      }

      _movies.remove(decodedId);
      _movies[movie.id] = movie;

      return _json({'id': movie.id, 'movie': MovieJson.toJson(movie)});
    } on FormatException catch (error) {
      return _json({'error': error.message}, status: 400);
    } on ArgumentError catch (error) {
      return _json({'error': error.toString()}, status: 400);
    }
  }

  Response _deleteMovie(Request request, String id) {
    final decodedId = request.url.pathSegments.last;
    final removed = _movies.remove(decodedId);

    if (removed == null) {
      return _json({'error': 'Фільм не знайдено'}, status: 404);
    }

    return Response(204);
  }
}
