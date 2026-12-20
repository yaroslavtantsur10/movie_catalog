import 'dart:io';

import 'package:movie_catalog/movie_catalog.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  late Directory directory;
  late String filePath;
  late MovieCli cli;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('movie_cli_test_');
    filePath = p.join(directory.path, 'movies.json');
    cli = MovieCli();

    await MovieStorage().saveJson(filePath, [
      Movie.fromCsv('Inception;Christopher Nolan;2010;148;Sci-Fi;8.8'),
      Movie.fromCsv('Titanic;James Cameron;1997;194;Drama;7.9'),
    ]);
  });

  tearDown(() async {
    await directory.delete(recursive: true);
  });

  test('Shows global help', () async {
    expect(await cli.run(['--help']), 0);
  });

  test('Shows command help', () async {
    expect(await cli.run(['list', '--help']), 0);
  });

  test('Lists movies from JSON file', () async {
    expect(await cli.run(['list', '--file', filePath]), 0);
  });

  test('Calculates filtered statistics', () async {
    expect(
      await cli.run(['stats', '--file', filePath, '--min-rating', '8.5']),
      0,
    );
  });

  test('Handles empty filtered catalog', () async {
    expect(
      await cli.run(['stats', '--file', filePath, '--min-rating', '10']),
      0,
    );
  });

  for (final rating in ['15', '-1', 'abc', 'NaN', 'Infinity']) {
    test('Rejects invalid rating $rating', () async {
      expect(
        await cli.run(['list', '--file', filePath, '--min-rating', rating]),
        1,
      );
    });
  }

  test('Rejects unknown command', () async {
    expect(await cli.run(['unknown']), 1);
  });

  test('Rejects missing file', () async {
    expect(
      await cli.run(['list', '--file', p.join(directory.path, 'missing.json')]),
      1,
    );
  });
}
