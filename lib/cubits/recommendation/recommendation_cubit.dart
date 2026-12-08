import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/recommendation_models.dart';
import '../../services/recommendation_store.dart';

part 'recommendation_state.dart';

/// Rekomendasi makanan, vitamin, aktivitas fisik, dan gaya hidup dari database,
/// sesuai kategori BMI terbaru pengguna.
class RecommendationCubit extends Cubit<RecommendationState> {
  RecommendationCubit(this._store) : super(const RecommendationState());

  final RecommendationStore _store;
  int _requestId = 0;

  /// [force] = ambil ulang dari server walau kategori yang sama sudah dimuat.
  Future<void> load(String category, {bool force = false}) async {
    if (!force &&
        state.category == category &&
        (state.status == RecommendationStatus.loaded ||
            state.status == RecommendationStatus.loading)) {
      return;
    }
    final requestId = ++_requestId;
    emit(RecommendationState(
      status: RecommendationStatus.loading,
      category: category,
      // Data kategori yang sama tetap tampil selama penyegaran.
      data: state.category == category ? state.data : null,
    ));
    final data = await _store.getRecommendations(category);
    if (isClosed || requestId != _requestId || state.category != category) return; // sudah ada permintaan baru
    emit(data == null
        ? RecommendationState(
            status: RecommendationStatus.failure,
            category: category,
            data: state.data,
          )
        : RecommendationState(
            status: RecommendationStatus.loaded,
            category: category,
            data: data,
          ));
  }

  void reset() {
    _requestId++;
    emit(const RecommendationState());
  }
}
