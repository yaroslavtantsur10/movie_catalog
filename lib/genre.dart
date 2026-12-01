/// Жанри фільмів із додатковими властивостями.
enum Genre {
  sciFi('Sci-Fi', 'Наукова фантастика'),
  drama('Drama', 'Драма'),
  action('Action', 'Бойовик'),
  animation('Animation', 'Анімація');

  /// Назва жанру у вхідних даних.
  final String csvName;

  /// Українська назва жанру.
  final String ukrainianName;

  const Genre(this.csvName, this.ukrainianName);

  /// Повертає опис жанру.
  String describe() => '$csvName — $ukrainianName';

  /// Визначає жанр за назвою у CSV.
  static Genre fromCsv(String value) {
    return values.firstWhere(
      (genre) => genre.csvName == value.trim(),
      orElse: () => throw FormatException('Невідомий жанр: $value'),
    );
  }
}
