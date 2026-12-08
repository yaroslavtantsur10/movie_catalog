import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../movie_catalog.dart';
import 'movie_json.dart';

/// Файлове сховище каталогу фільмів.
class MovieStorage {
  /// Зберігає каталог у JSON-файл.
  Future<void> saveJson(String filePath, List<Movie> movies) async {
    final file = File(filePath);

    await file.parent.create(recursive: true);

    final data = movies.map(MovieJson.toJson).toList();

    final json = const JsonEncoder.withIndent('  ').convert(data);

    await file.writeAsString(json, encoding: utf8);
  }

  /// Завантажує каталог із JSON-файлу.
  Future<List<Movie>> loadJson(String filePath) async {
    final file = File(filePath);

    final content = await file.readAsString(encoding: utf8);
    final data = jsonDecode(content);

    if (data is! List) {
      throw const FormatException('Очікується масив JSON');
    }

    return data.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Некоректний об’єкт JSON');
      }

      return MovieJson.fromJson(item);
    }).toList();
  }

  /// Зчитує CSV-файл потоково, пропускаючи некоректні записи.
  Stream<Movie> readCsv(String filePath) async* {
    final lines = File(filePath)
        .openRead()
        .transform(utf8.decoder)
        .transform(const LineSplitter());

    await for (final line in lines) {
      final movie = parseMovie(line);

      if (movie != null && validateMovie(movie).isEmpty) {
        yield movie;
      }
    }
  }

  /// Формує шлях до файлу в каталозі data.
  String dataPath(String fileName) {
    return p.join('data', fileName);
  }
}
