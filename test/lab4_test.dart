import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:movie_catalog/movie_catalog.dart';
import 'package:movie_catalog/src/movie_api.dart';
import 'package:movie_catalog/src/movie_json.dart';
import 'package:movie_catalog/src/movie_server.dart';
import 'package:movie_catalog/src/movie_storage.dart';
import 'package:path/path.dart' as p;
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  final movie = Movie.fromCsv(
    'Inception;Christopher Nolan;2010;148;Sci-Fi;8.8',
  );

  final storage = MovieStorage();

  group('JSON serialization', () {
    test('Converts movie to JSON', () {
      final json = MovieJson.toJson(movie);

      expect(json['title'], 'Inception');
      expect(json['director'], 'Christopher Nolan');
      expect(json['year'], 2010);
      expect(json['duration'], 148);
      expect(json['genre'], 'Sci-Fi');
      expect(json['rating'], 8.8);
    });

    test('Restores movie from JSON', () {
      final restored = MovieJson.fromJson(MovieJson.toJson(movie));

      expect(restored, movie);
    });

    test('Rejects missing fields', () {
      expect(
        () => MovieJson.fromJson({'title': 'Inception'}),
        throwsFormatException,
      );
    });

    test('Rejects invalid field types', () {
      final json = MovieJson.toJson(movie);
      json['year'] = '2010';

      expect(() => MovieJson.fromJson(json), throwsFormatException);
    });

    test('Rejects invalid rating', () {
      final json = MovieJson.toJson(movie);
      json['rating'] = 15;

      expect(() => MovieJson.fromJson(json), throwsFormatException);
    });

    test('Rejects empty title', () {
      final json = MovieJson.toJson(movie);
      json['title'] = '';

      expect(() => MovieJson.fromJson(json), throwsFormatException);
    });
  });

  group('File storage', () {
    late Directory directory;
    late String filePath;

    setUp(() async {
      directory = await Directory.systemTemp.createTemp('movie_catalog_test_');

      filePath = p.join(directory.path, 'movies.json');
    });

    tearDown(() async {
      await directory.delete(recursive: true);
    });

    test('Saves and loads movies', () async {
      await storage.saveJson(filePath, [movie]);

      expect(await File(filePath).exists(), isTrue);

      final movies = await storage.loadJson(filePath);

      expect(movies, [movie]);
    });

    test('Saves empty catalog', () async {
      await storage.saveJson(filePath, []);

      expect(await storage.loadJson(filePath), isEmpty);
    });

    test('Handles missing file', () async {
      await expectLater(
        storage.loadJson(filePath),
        throwsA(isA<FileSystemException>()),
      );
    });

    test('Rejects malformed JSON', () async {
      await File(filePath).writeAsString('invalid json');

      await expectLater(storage.loadJson(filePath), throwsFormatException);
    });

    test('Rejects JSON object instead of array', () async {
      await File(filePath).writeAsString('{}');

      await expectLater(storage.loadJson(filePath), throwsFormatException);
    });

    test('Reads CSV and skips invalid records', () async {
      final csvPath = p.join(directory.path, 'movies.csv');

      await File(csvPath).writeAsString(
        'Inception;Christopher Nolan;2010;148;Sci-Fi;8.8\n'
        'invalid record\n'
        'Interstellar;Christopher Nolan;2014;169;Sci-Fi;8.7\n',
      );

      final movies = await storage.readCsv(csvPath).toList();

      expect(movies, hasLength(2));
      expect(movies.first.title, 'Inception');
      expect(movies.last.title, 'Interstellar');
    });
  });

  group('External HTTP API', () {
    test('Returns search results', () async {
      final client = MockClient((request) async {
        expect(request.url.host, 'api.tvmaze.com');
        expect(request.url.queryParameters['q'], 'Sherlock');

        return http.Response(
          jsonEncode([
            {
              'show': {
                'name': 'Sherlock',
                'rating': {'average': 8.9},
              },
            },
          ]),
          200,
        );
      });

      addTearDown(client.close);

      final api = MovieApi(client);
      final results = await api.search('Sherlock');

      expect(results, hasLength(1));
      expect(results.first['name'], 'Sherlock');
    });

    test('Rejects empty search query', () async {
      final client = MockClient((request) async {
        fail('HTTP request must not be sent');
      });

      addTearDown(client.close);

      final api = MovieApi(client);

      await expectLater(api.search(''), throwsArgumentError);
    });

    test('Handles HTTP error', () async {
      final client = MockClient((request) async => http.Response('Error', 500));

      addTearDown(client.close);

      final api = MovieApi(client);

      await expectLater(
        api.search('Sherlock'),
        throwsA(isA<http.ClientException>()),
      );
    });

    test('Rejects invalid API response', () async {
      final client = MockClient((request) async => http.Response('{}', 200));

      addTearDown(client.close);

      final api = MovieApi(client);

      await expectLater(api.search('Sherlock'), throwsFormatException);
    });
  });

  group('Shelf REST API', () {
    late Handler handler;

    final moviePath = '/movies/${Uri.encodeComponent(movie.id)}';

    Request request(String method, String path, {String? body}) {
      return Request(
        method,
        Uri.parse('http://localhost$path'),
        body: body,
        headers: {'content-type': 'application/json'},
      );
    }

    setUp(() {
      handler = MovieServer([movie]).handler;
    });

    test('GET returns service information', () async {
      final response = await handler(request('GET', '/'));

      expect(response.statusCode, 200);

      final data = jsonDecode(await response.readAsString());

      expect(data['status'], 'running');
    });

    test('GET returns catalog', () async {
      final response = await handler(request('GET', '/movies'));

      expect(response.statusCode, 200);

      final data = jsonDecode(await response.readAsString());

      expect(data, hasLength(1));
    });

    test('GET finds movie by encoded ID', () async {
      final response = await handler(request('GET', moviePath));

      expect(response.statusCode, 200);

      final data = jsonDecode(await response.readAsString());

      expect(data['title'], 'Inception');
    });

    test('GET returns 404 for missing movie', () async {
      final response = await handler(request('GET', '/movies/missing'));

      expect(response.statusCode, 404);
    });

    test('POST creates movie', () async {
      final newMovie = Movie.fromCsv(
        'Interstellar;Christopher Nolan;2014;169;Sci-Fi;8.7',
      );

      final response = await handler(
        request(
          'POST',
          '/movies',
          body: jsonEncode(MovieJson.toJson(newMovie)),
        ),
      );

      expect(response.statusCode, 201);

      final data = jsonDecode(await response.readAsString());

      expect(data['id'], newMovie.id);
    });

    test('POST returns 409 for duplicate movie', () async {
      final response = await handler(
        request('POST', '/movies', body: jsonEncode(MovieJson.toJson(movie))),
      );

      expect(response.statusCode, 409);
    });

    test('POST returns 400 for malformed JSON', () async {
      final response = await handler(
        request('POST', '/movies', body: 'invalid json'),
      );

      expect(response.statusCode, 400);
    });

    test('Updates and deletes movie with persistence', () async {
      final directory = await Directory.systemTemp.createTemp(
        'movie_server_test_',
      );

      addTearDown(() async {
        await directory.delete(recursive: true);
      });

      final filePath = p.join(directory.path, 'movies.json');

      await storage.saveJson(filePath, [movie]);

      final persistentHandler = MovieServer([
        movie,
      ], filePath: filePath).handler;

      final updated = MovieJson.toJson(movie);
      updated['rating'] = 9.0;

      final putResponse = await persistentHandler(
        request('PUT', moviePath, body: jsonEncode(updated)),
      );

      expect(putResponse.statusCode, 200);

      final savedMovies = await storage.loadJson(filePath);

      expect(savedMovies.single.rating, 9.0);

      final deleteResponse = await persistentHandler(
        request('DELETE', moviePath),
      );

      expect(deleteResponse.statusCode, 204);
      expect(await storage.loadJson(filePath), isEmpty);

      final getResponse = await persistentHandler(request('GET', moviePath));

      expect(getResponse.statusCode, 404);
    });
  });
}
