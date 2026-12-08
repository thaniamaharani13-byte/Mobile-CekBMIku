import 'package:equatable/equatable.dart';

/// Satu rekomendasi dari tabel lifestyle_suggestions.
class LifestyleSuggestionItem extends Equatable {
  const LifestyleSuggestionItem({
    required this.id,
    required this.title,
    required this.content,
    required this.type,
    this.sourceUrl,
    this.imageUrl,
  });

  final String id;
  final String title;
  final String content;

  /// "Makanan", "Aktivitas Fisik", atau "Gaya Hidup" (kolom type).
  final String type;
  final String? sourceUrl;
  final String? imageUrl;

  /// Tab di layar rekomendasi: 0 = Makanan, 1 = Aktivitas Fisik, 2 = Gaya Hidup
  /// (jenis yang tidak dikenal dimasukkan ke Gaya Hidup).
  int get tab {
    final t = type.toLowerCase();
    if (t.contains('makan') || t.contains('nutri') || t.contains('gizi')) return 0;
    if (t.contains('aktiv') ||
        t.contains('olahraga') ||
        t.contains('latihan') ||
        t.contains('fisik')) {
      return 1;
    }
    return 2;
  }

  @override
  List<Object?> get props => [id, title, content, type, sourceUrl, imageUrl];
}

/// Rekomendasi untuk satu kategori BMI (tabel makanan_vitamin + lifestyle_suggestions).
class RecommendationData extends Equatable {
  const RecommendationData({
    required this.category,
    this.foodItems = const [],
    this.vitaminItems = const [],
    this.suggestions = const [],
  });

  final String category;
  final List<String> foodItems;
  final List<String> vitaminItems;
  final List<LifestyleSuggestionItem> suggestions;

  bool get isEmpty =>
      foodItems.isEmpty && vitaminItems.isEmpty && suggestions.isEmpty;

  @override
  List<Object?> get props => [category, foodItems, vitaminItems, suggestions];
}
