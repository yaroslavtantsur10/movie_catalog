/// Базовий клас об'єктів, які мають назву.
abstract class TitledItem {
  /// Створює об'єкт із назвою.
  const TitledItem();

  /// Повертає назву об'єкта.
  String get title;
}

/// Домішка для форматування назви фільму.
mixin TitleFormatter on TitledItem {
  /// Повертає назву фільму у верхньому регістрі.
  String get formattedTitle => title.toUpperCase();
}

/// Базовий тип елемента каталогу фільмів.
sealed class CatalogItem extends TitledItem {
  @override
  final String title;

  /// Створює елемент каталогу.
  const CatalogItem(this.title);

  /// Повертає опис елемента каталогу.
  String describe();
}

/// Художній фільм.
final class FeatureFilm extends CatalogItem with TitleFormatter {
  /// Створює художній фільм.
  const FeatureFilm(super.title);

  @override
  String describe() => '$title — художній фільм';
}

/// Анімаційний фільм.
final class AnimatedFilm extends CatalogItem with TitleFormatter {
  /// Створює анімаційний фільм.
  const AnimatedFilm(super.title);

  @override
  String describe() => '$title — анімаційний фільм';
}

/// Документальний фільм.
final class DocumentaryFilm extends CatalogItem {
  /// Створює документальний фільм.
  const DocumentaryFilm(super.title);

  @override
  String describe() => '$title — документальний фільм';
}

/// Короткометражний фільм.
final class ShortFilm extends CatalogItem {
  /// Створює короткометражний фільм.
  const ShortFilm(super.title);

  @override
  String describe() => '$title — короткометражний фільм';
}

/// Визначає категорію елемента за його підтипом.
String getCategory(CatalogItem item) => switch (item) {
  FeatureFilm() => 'Художній',
  AnimatedFilm() => 'Анімаційний',
  DocumentaryFilm() => 'Документальний',
  ShortFilm() => 'Короткометражний',
};
