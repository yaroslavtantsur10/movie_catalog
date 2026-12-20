import 'package:movie_catalog/movie_catalog.dart';
import 'package:test/test.dart';

void main() {
  test('Parses typed TVmaze model', () {
    final show = TvMazeShow.fromJson({
      'name': 'Sherlock',
      'premiered': '2010-07-25',
      'rating': {'average': 8.9},
    });

    expect(show.name, 'Sherlock');
    expect(show.premiered, '2010-07-25');
    expect(show.rating, 8.9);
  });

  test('Supports nullable fields', () {
    final show = TvMazeShow.fromJson({
      'name': 'Sherlock',
      'premiered': null,
      'rating': {'average': null},
    });

    expect(show.premiered, isNull);
    expect(show.rating, isNull);
  });

  test('Supports missing optional fields', () {
    final show = TvMazeShow.fromJson({'name': 'Sherlock'});

    expect(show.premiered, isNull);
    expect(show.rating, isNull);
  });

  test('Rejects invalid name', () {
    expect(() => TvMazeShow.fromJson({'name': 123}), throwsFormatException);
  });

  test('Rejects invalid premiere date type', () {
    expect(
      () => TvMazeShow.fromJson({'name': 'Sherlock', 'premiered': 2010}),
      throwsFormatException,
    );
  });

  test('Rejects invalid rating type', () {
    expect(
      () => TvMazeShow.fromJson({
        'name': 'Sherlock',
        'rating': {'average': 'high'},
      }),
      throwsFormatException,
    );
  });

  test('Rejects rating outside allowed range', () {
    expect(
      () => TvMazeShow.fromJson({
        'name': 'Sherlock',
        'rating': {'average': 15},
      }),
      throwsFormatException,
    );
  });

  test('Serializes and restores typed model', () {
    const original = TvMazeShow(
      name: 'Sherlock',
      premiered: '2010-07-25',
      rating: 8.9,
    );

    final restored = TvMazeShow.fromJson(original.toJson());

    expect(restored.name, original.name);
    expect(restored.premiered, original.premiered);
    expect(restored.rating, original.rating);
  });
}
