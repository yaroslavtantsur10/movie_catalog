/// Типізована модель результату пошуку TVmaze.
class TvMazeShow {
  final String name;
  final String? premiered;
  final double? rating;

  const TvMazeShow({required this.name, this.premiered, this.rating});
  factory TvMazeShow.fromJson(Map<String, Object?> json) {
    final name = json['name'];
    final premiered = json['premiered'];
    final ratingData = json['rating'];

    if (name is! String || name.trim().isEmpty) {
      throw const FormatException('Некоректна назва серіалу');
    }

    if (premiered != null && premiered is! String) {
      throw const FormatException('Некоректна дата прем’єри');
    }

    if (ratingData != null && ratingData is! Map<String, Object?>) {
      throw const FormatException('Некоректний формат рейтингу');
    }

    final average = ratingData is Map<String, Object?>
        ? ratingData['average']
        : null;

    if (average != null &&
        (average is! num || !average.isFinite || average < 0 || average > 10)) {
      throw const FormatException('Некоректне значення рейтингу');
    }

    return TvMazeShow(
      name: name,
      premiered: premiered is String ? premiered : null,
      rating: average is num ? average.toDouble() : null,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'name': name,
      'premiered': premiered,
      'rating': {'average': rating},
    };
  }
}
