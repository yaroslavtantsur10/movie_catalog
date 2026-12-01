import 'package:movie_catalog/movie.dart';

void main() {
  const data = 'Inception;Christopher Nolan;2010;148;Sci-Fi;8.8';

  final movie = Movie.fromCsv(data);

  print('СТВОРЕННЯ ОБ’ЄКТА ФІЛЬМУ');
  print(movie);
  print('Режисер: ${movie.director}');
  print('Вік фільму: ${movie.age} років');
  print('Тривалість: ${movie.durationInHours.toStringAsFixed(2)} год');
  print('Високий рейтинг: ${movie.isHighlyRated}');

  final first = Movie.cached(data);
  final second = Movie.cached(data);

  print('\nПЕРЕВІРКА КЕШУВАННЯ');
  print('Один і той самий об’єкт: ${identical(first, second)}');
}
