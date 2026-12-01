/// Інтерфейс сутності з унікальним ідентифікатором.
abstract interface class Identifiable {
  /// Повертає ідентифікатор сутності.
  String get id;
}

/// Узагальнене сховище сутностей каталогу.
class Repository<T extends Identifiable> {
  final Map<String, T> _items = {};

  /// Додає сутність до сховища.
  void add(T item) {
    _items[item.id] = item;
  }

  /// Знаходить сутність за ідентифікатором.
  T? findById(String id) => _items[id];

  /// Видаляє сутність за ідентифікатором.
  bool remove(String id) => _items.remove(id) != null;

  /// Повертає сутності, які відповідають умові.
  Iterable<T> where(bool Function(T) test) {
    return _items.values.where(test);
  }

  /// Повертає всі сутності сховища.
  List<T> get all => List.unmodifiable(_items.values);

  /// Повертає кількість сутностей.
  int get count => _items.length;
}
