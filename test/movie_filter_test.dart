import 'dart:convert';

import 'package:movie_catalog/movie_catalog.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  final server = MovieServer([
    Movie.fromCsv('Inception;Christopher Nolan;2010;148;Sci-Fi;8.8'),
    Movie.fromCsv('Titanic;James Cameron;1997;194;Drama;7.9'),
    Movie.fromCsv('Gladiator;Ridley Scott;2000;155;Drama;8.5'),
  ]);

  Future<Response> get(String query) async {
    return await server.handler(
      Request('GET', Uri.parse('http://localhost/movies$query')),
    );
  }

  test('Returns all movies without filter', () async {
    final response = await get('');
    expect(response.statusCode, 200);
    expect(jsonDecode(await response.readAsString()), hasLength(3));
  });

  test('Filters movies by minimum rating', () async {
    final response = await get('?minRating=8.5');
    expect(response.statusCode, 200);

    final data = jsonDecode(await response.readAsString()) as List;
    expect(data, hasLength(2));
    expect(
      data.map((item) => item['title']),
      containsAll(['Inception', 'Gladiator']),
    );
  });

  test('Returns empty list when no movies match', () async {
    final response = await get('?minRating=10');
    expect(response.statusCode, 200);
    expect(jsonDecode(await response.readAsString()), isEmpty);
  });

  for (final rating in ['15', '-1', 'abc', 'NaN', 'Infinity', '']) {
    test('Rejects invalid minRating: $rating', () async {
      final response = await get('?minRating=$rating');
      expect(response.statusCode, 400);
    });
  }
}
