import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/recommendation/recommendation_cubit.dart';
import '../services/recommendation_store.dart';

/// Scope terpisah per halaman/kategori agar data hasil BMI lama dan baru
/// tidak saling menimpa. Tidak memerlukan perubahan main.dart.
class RecommendationScope extends StatelessWidget {
  const RecommendationScope({
    super.key,
    required this.category,
    required this.builder,
  });

  final String category;
  final Widget Function(BuildContext context, RecommendationState state) builder;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<RecommendationCubit>(
      key: ValueKey(category),
      create: (_) => RecommendationCubit(RecommendationStore())..load(category),
      child: BlocBuilder<RecommendationCubit, RecommendationState>(builder: builder),
    );
  }
}
