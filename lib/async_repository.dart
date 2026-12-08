import 'repository.dart';

/// Р С’РЎРѓР С‘Р Р…РЎвЂ¦РЎР‚Р С•Р Р…Р Р…Р Вµ РЎРѓРЎвЂ¦Р С•Р Р†Р С‘РЎвЂ°Р Вµ РЎРѓРЎС“РЎвЂљР Р…Р С•РЎРѓРЎвЂљР ВµР в„– Р С”Р В°РЎвЂљР В°Р В»Р С•Р С–РЎС“.
class AsyncRepository<T extends Identifiable> {
  final Map<String, T> _items = {};
  final Duration delay;

  AsyncRepository({this.delay = const Duration(milliseconds: 300)});

  Future<T?> load(String id) async {
    await Future<void>.delayed(delay);
    return _items[id];
  }

  Future<void> save(T item) async {
    await Future<void>.delayed(delay);

    if (item.id.trim().isEmpty) {
      throw ArgumentError(
        'Р вЂ Р Т‘Р ВµР Р…РЎвЂљР С‘РЎвЂћРЎвЂ“Р С”Р В°РЎвЂљР С•РЎР‚ Р Р…Р Вµ Р СР С•Р В¶Р Вµ Р В±РЎС“РЎвЂљР С‘ Р С—Р С•РЎР‚Р С•Р В¶Р Р…РЎвЂ“Р С.',
      );
    }

    _items[item.id] = item;
  }

  Future<bool> remove(String id) async {
    await Future<void>.delayed(delay);
    return _items.remove(id) != null;
  }

  Future<List<T>> loadAll() async {
    await Future<void>.delayed(delay);
    return List<T>.unmodifiable(_items.values);
  }
}
