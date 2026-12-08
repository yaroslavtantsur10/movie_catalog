import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:movie_catalog/src/movie_api.dart';

/// Демонстрація роботи із зовнішнім REST API.
Future<void> main() async {
  final client = http.Client();
  final api = MovieApi(client);

  print('=== Робота із зовнішнім REST API ===');
  print('Сервіс: TVmaze');
  print('Пошуковий запит: Sherlock');

  try {
    final stopwatch = Stopwatch()..start();

    final results = await api.search('Sherlock');

    stopwatch.stop();

    print('\nHTTP-запит виконано успішно.');
    print('Знайдено результатів: ${results.length}');
    print('Час запиту: ${stopwatch.elapsedMilliseconds} мс');

    print('\n--- Результати пошуку ---');

    for (final show in results.take(5)) {
      final name = show['name'];
      final premiered = show['premiered'];
      final rating = show['rating'];

      final average = rating is Map ? rating['average'] : null;

      print(
        '$name | Дата прем’єри: $premiered | '
        'Рейтинг: ${average ?? "відсутній"}',
      );
    }

    await Directory('data').create(recursive: true);

    final file = File('data/api_results.json');

    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert(results),
      encoding: utf8,
    );

    print('\nРезультати збережено: ${file.path}');

    print('\n--- Перевірка некоректного запиту ---');

    try {
      await api.search('');
    } on ArgumentError catch (error) {
      print('Помилку перехоплено: ${error.message}');
    }
  } on TimeoutException {
    print('Помилка: перевищено час очікування.');
    exitCode = 1;
  } on http.ClientException catch (error) {
    print('Мережева помилка: ${error.message}');
    exitCode = 1;
  } on FormatException catch (error) {
    print('Помилка JSON: ${error.message}');
    exitCode = 1;
  } on FileSystemException catch (error) {
    print('Файлова помилка: ${error.message}');
    exitCode = 1;
  } finally {
    client.close();
    print('\nHTTP-клієнт закрито.');
  }
}
