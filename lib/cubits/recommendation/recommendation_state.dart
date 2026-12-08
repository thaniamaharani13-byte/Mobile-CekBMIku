part of 'recommendation_cubit.dart';

enum RecommendationStatus { initial, loading, loaded, failure }

class RecommendationState extends Equatable {
  const RecommendationState({
    this.status = RecommendationStatus.initial,
    this.category,
    this.data,
  });

  final RecommendationStatus status;

  /// Kategori BMI yang sedang dimuat / sudah dimuat.
  final String? category;
  final RecommendationData? data;

  @override
  List<Object?> get props => [status, category, data];
}
