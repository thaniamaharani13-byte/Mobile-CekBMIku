import 'package:flutter/foundation.dart';

import '../models/recommendation_models.dart';
import 'api_client.dart';
import 'api_config.dart';
import 'media_url.dart';

/// Rekomendasi berasal dari server, bukan dari daftar saran lokal.
class RecommendationStore {
  Future<RecommendationData?> getRecommendations(String category) async {
    if (!ApiConfig.enabled) return null;
    try {
      final res = await ApiClient.instance.get(
        '/recommendations', query: {'category': category},
      );
      final data = res is Map ? res['data'] : null;
      if (data is! Map) return null;
      List<String> strings(dynamic value) => value is List
          ? value.map((e) => '$e'.trim()).where((e) => e.isNotEmpty).toList()
          : <String>[];
      String? optional(dynamic value) {
        final text = value?.toString().trim() ?? '';
        return text.isEmpty ? null : text;
      }
      final raw = data['suggestions'];
      final suggestions = raw is List
          ? raw.whereType<Map>().map((j) => LifestyleSuggestionItem(
                id: '${j['id']}',
                title: optional(j['title']) ?? '',
                content: optional(j['content']) ?? '',
                type: optional(j['type']) ?? '',
                sourceUrl: optional(j['sourceUrl']),
                imageUrl: MediaUrl.resolve(optional(j['image'])),
              )).toList()
          : <LifestyleSuggestionItem>[];
      return RecommendationData(
        category: optional(data['category']) ?? category,
        foodItems: strings(data['foodItems']),
        vitaminItems: strings(data['vitaminItems']),
        suggestions: suggestions,
      );
    } catch (error) {
      debugPrint('CEKBMI RECOMMENDATIONS: gagal memuat kategori $category: $error');
      return null;
    }
  }
}
