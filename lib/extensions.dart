/// Методи розширення для рядків каталогу фільмів.
extension MovieStringExtension on String {
  /// Повертає кількість полів у рядку CSV.
  int get csvFieldCount => split(';').length;

  /// Перевіряє структуру рядка з даними фільму.
  bool hasValidMovieFormat() {
    final parts = split(';');

    return parts.length == 6 && parts.every((part) => part.trim().isNotEmpty);
  }
}
