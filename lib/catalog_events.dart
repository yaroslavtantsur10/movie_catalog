import 'dart:async';

import 'movie.dart';

/// Тип події каталогу.
enum CatalogEventType { added, updated, removed }

/// Подія зміни каталогу фільмів.
class CatalogEvent {
  /// Тип події.
  final CatalogEventType type;

  /// Фільм, пов'язаний із подією.
  final Movie movie;

  /// Створює подію каталогу.
  const CatalogEvent(this.type, this.movie);

  @override
  String toString() {
    return '${type.name}: $movie';
  }
}

/// Керує потоком подій каталогу.
class CatalogEvents {
  final _controller = StreamController<CatalogEvent>.broadcast();

  /// Потік подій для підписників.
  Stream<CatalogEvent> get stream => _controller.stream;

  /// Повідомляє про додавання фільму.
  void added(Movie movie) {
    _controller.add(CatalogEvent(CatalogEventType.added, movie));
  }

  /// Повідомляє про оновлення фільму.
  void updated(Movie movie) {
    _controller.add(CatalogEvent(CatalogEventType.updated, movie));
  }

  /// Повідомляє про видалення фільму.
  void removed(Movie movie) {
    _controller.add(CatalogEvent(CatalogEventType.removed, movie));
  }

  /// Закриває потік подій.
  Future<void> close() async {
    await _controller.close();
  }
}
