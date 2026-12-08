import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;

import 'package:movie_catalog/src/movie_server.dart';
import 'package:movie_catalog/src/movie_storage.dart';

/// Запуск HTTP-сервісу каталогу фільмів.
Future<void> main() async {
  final storage = MovieStorage();

  final filePath = storage.dataPath('movies.json');

  final movies = await storage.loadJson(filePath);

  final api = MovieServer(movies, filePath: filePath);

  final handler = const Pipeline()
      .addMiddleware(logRequests())
      .addHandler(api.handler);

  final server = await shelf_io.serve(
    handler,
    InternetAddress.loopbackIPv4,
    8080,
  );

  print('=== HTTP-сервіс каталогу фільмів ===');
  print('Сервер успішно запущено.');
  print('Адреса: http://localhost:${server.port}');
  print('Завантажено фільмів: ${movies.length}');
  print('Файл каталогу: $filePath');
  print('Автоматичне збереження: увімкнено.');
  print('');
  print('GET    /movies');
  print('GET    /movies/<id>');
  print('POST   /movies');
  print('PUT    /movies/<id>');
  print('DELETE /movies/<id>');
  print('');
  print('Для зупинки сервера натисніть Ctrl+C.');
}
