import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:url_launcher/url_launcher.dart';

import '../blocs/auth/auth_bloc.dart';
import '../cubits/profile/profile_cubit.dart';
import '../cubits/recommendation/recommendation_cubit.dart';
import '../models/models.dart';
import '../models/recommendation_models.dart';
import '../widgets/recommendation_scope.dart';

/// Tiga tab rekomendasi sesuai Figma: Makanan, Aktivitas Fisik, Gaya Hidup.
/// Isinya diambil dari database sesuai kategori BMI terbaru pengguna
/// (tabel makanan_vitamin dan lifestyle_suggestions).
/// Tidak ada bottom navigation pada halaman detail ini (seperti pada desain).
class LifestyleRecommendationsScreen extends StatefulWidget {
  const LifestyleRecommendationsScreen({super.key, this.initialTab = 0});

  /// 0: Makanan, 1: Aktivitas Fisik, 2: Gaya Hidup.
  final int initialTab;

  @override
  State<LifestyleRecommendationsScreen> createState() =>
      _LifestyleRecommendationsScreenState();
}

class _LifestyleRecommendationsScreenState
    extends State<LifestyleRecommendationsScreen> {
  static const _ink = Color(0xFF192F52);
  static const _blue = Color(0xFF2962EF);
  static const _muted = Color(0xFF788BAB);
  static const _border = Color(0xFFDDE7F5);
  static const _soft = Color(0xFFF7F9FD);
  static const _summaryBg = Color(0xFFEDF3FF);

  int _selected = 0;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialTab >= 0 && widget.initialTab <= 2
        ? widget.initialTab
        : 0;
    final email = context.read<AuthBloc>().state.user?.email;
    if (email != null) {
      // Baca riwayat akun yang login, bukan data contoh dari desain.
      context.read<ProfileCubit>().load(email);
    }
  }

  /// Kategori BMI dari hasil pemeriksaan terbaru (null = belum pernah mengecek).
  String? _latestCategory(List<BmiResult> history) {
    if (history.isEmpty) return null;
    final items = [...history]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final category = items.first.category;
    return category.isEmpty ? null : category;
  }

  String _bmiLabel(List<BmiResult> history) {
    if (history.isEmpty) return 'Belum ada data';
    final items = [...history]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    switch (items.first.category) {
      case 'Kurus':
        return 'Kurus (<18,5)';
      case 'Normal':
        return 'Normal (18,5–24,9)';
      case 'Kelebihan Berat Badan':
        return 'Berlebih (25–29,9)';
      case 'Obesitas':
        return 'Obesitas (≥30)';
      default:
        return items.first.category;
    }
  }

  Widget _bmiSummary(List<BmiResult> history) {
    final empty = history.isEmpty;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: _summaryBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Text('Kategori BMI Kamu',
                style: TextStyle(
                    color: _ink, fontWeight: FontWeight.w800, fontSize: 13)),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
              decoration: BoxDecoration(
                color: empty
                    ? const Color(0xFFE2E8F1)
                    : const Color(0xFFD2FAE6),
                borderRadius: BorderRadius.circular(40),
              ),
              child: Text(
                _bmiLabel(history),
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: empty
                      ? const Color(0xFF5D6B85)
                      : const Color(0xFF086A51),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabs() {
    const labels = ['Makanan', 'Aktivitas Fisik', 'Gaya Hidup'];
    return Row(
      children: List.generate(labels.length, (index) {
        final active = _selected == index;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: index == labels.length - 1 ? 0 : 6),
            child: Semantics(
              button: true,
              selected: active,
              child: Material(
                color: active ? _blue : _soft,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => setState(() => _selected = index),
                  child: SizedBox(
                    height: 39,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(labels[index],
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 11.7,
                                color: active ? Colors.white : _muted,
                                fontWeight: FontWeight.w700,
                              )),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  static const _tabLabels = ['Makanan', 'Aktivitas Fisik', 'Gaya Hidup'];

  static IconData _tabIcon(int tab) => switch (tab) {
        0 => Icons.restaurant_outlined,
        1 => Icons.directions_run_outlined,
        _ => Icons.favorite_border,
      };

  Future<void> _openSource(String url) async {
    try {
      final opened =
          await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      if (!opened && mounted) _toast('Tidak dapat membuka tautan. Periksa aplikasi browser.');
    } catch (_) {
      if (mounted) _toast('Gagal membuka tautan.');
    }
  }

  void _toast(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Widget _tipImage(LifestyleSuggestionItem tip, int tab) {
    Widget placeholder() => Container(
          width: 72,
          height: 91,
          color: _summaryBg,
          child: Icon(_tabIcon(tab), color: _blue),
        );
    final url = tip.imageUrl;
    if (url == null) return placeholder();
    return Image.network(
      url,
      width: 72,
      height: 91,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => placeholder(),
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : placeholder(),
    );
  }

  Widget _tip(LifestyleSuggestionItem tip, int tab) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(11),
        constraints: const BoxConstraints(minHeight: 113),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: _border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: _tipImage(tip, tab),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(tip.title,
                        style: const TextStyle(
                          color: _ink,
                          fontSize: 12.1,
                          height: 1.23,
                          fontWeight: FontWeight.w800,
                        )),
                    const SizedBox(height: 7),
                    Text(tip.content,
                        style: const TextStyle(
                          color: _muted,
                          fontSize: 10.6,
                          height: 1.42,
                        )),
                    if (tip.sourceUrl != null) ...[
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: () => _openSource(tip.sourceUrl!),
                        borderRadius: BorderRadius.circular(8),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 3),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Text('Baca sumber',
                                style: TextStyle(color: _blue, fontSize: 10.6, fontWeight: FontWeight.w700)),
                            SizedBox(width: 3),
                            Icon(Icons.open_in_new, color: _blue, size: 12),
                          ]),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      );

  /// Kartu daftar (saran makanan / vitamin dari tabel makanan_vitamin).
  Widget _adviceCard(String title, IconData icon, List<String> lines) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: _border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: _summaryBg,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: _blue, size: 19),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(title,
                    style: const TextStyle(
                        color: _ink, fontSize: 12.6, fontWeight: FontWeight.w800)),
              ),
            ]),
            const SizedBox(height: 11),
            ...lines.map((line) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: CircleAvatar(radius: 2.5, backgroundColor: _blue),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          line.replaceFirst(RegExp(r'^\s*(?:[-•*]|\d+[.)])\s+'), ''),
                          style: const TextStyle(
                              color: _muted, fontSize: 10.9, height: 1.42),
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      );

  Widget _message({
    required IconData icon,
    required String title,
    required String text,
    String? actionLabel,
    VoidCallback? onAction,
  }) =>
      Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: _summaryBg,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(icon, color: _blue, size: 38),
            ),
            const SizedBox(height: 17),
            Text(title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: _ink, fontWeight: FontWeight.w800, fontSize: 17)),
            const SizedBox(height: 8),
            Text(text,
                textAlign: TextAlign.center,
                style: const TextStyle(color: _muted, fontSize: 12, height: 1.5)),
            if (actionLabel != null) ...[
              const SizedBox(height: 16),
              FilledButton(onPressed: onAction, child: Text(actionLabel)),
            ],
          ]),
        ),
      );

  Widget _content(BuildContext scopeContext, String category, RecommendationState rec) {
    final data = rec.data;
    if (data == null) {
      if (rec.status == RecommendationStatus.failure) {
        return _message(
          icon: Icons.cloud_off_outlined,
          title: 'Rekomendasi belum bisa dimuat',
          text: 'Periksa koneksi ke server, lalu coba lagi.',
          actionLabel: 'Coba Lagi',
          onAction: () =>
              scopeContext.read<RecommendationCubit>().load(category, force: true),
        );
      }
      return const Center(child: CircularProgressIndicator());
    }

    final tab = _selected;
    final widgets = <Widget>[];
    if (tab == 0) {
      if (data.foodItems.isNotEmpty) {
        widgets.add(_adviceCard('Saran Makanan', Icons.restaurant_outlined, data.foodItems));
      }
      if (data.vitaminItems.isNotEmpty) {
        widgets.add(_adviceCard('Vitamin & Suplemen', Icons.medication_outlined, data.vitaminItems));
      }
    }
    for (final tip in data.suggestions.where((t) => t.tab == tab)) {
      widgets.add(_tip(tip, tab));
    }

    if (widgets.isEmpty) {
      return _message(
        icon: _tabIcon(tab),
        title: 'Belum ada rekomendasi',
        text:
            'Rekomendasi ${_tabLabels[tab].toLowerCase()} untuk kategori ${data.category} belum tersedia di database.',
      );
    }

    const footers = [
      'Pilih makanan beragam dan sesuaikan porsinya dengan kebutuhan tubuh.',
      'Mulai perlahan sesuai kemampuan. Berhenti jika nyeri atau pusing; konsultasikan kondisi khusus dengan tenaga kesehatan.',
      'Saran umum untuk kebiasaan sehari-hari, bukan pengganti nasihat medis. Sesuaikan dengan kebutuhan dan kondisi pribadi.',
    ];

    return RefreshIndicator(
      onRefresh: () =>
          scopeContext.read<RecommendationCubit>().load(category, force: true),
      child: ListView.separated(
        key: ValueKey<int>(tab),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 18),
        itemCount: widgets.length + 1,
        separatorBuilder: (_, index) =>
            SizedBox(height: index == widgets.length - 1 ? 16 : 12),
        itemBuilder: (context, index) {
          if (index == widgets.length) {
            return Text(
              footers[tab],
              style: const TextStyle(color: _muted, fontSize: 10.4, height: 1.5),
            );
          }
          return widgets[index];
        },
      ),
    );
  }

  Widget _body(ProfileState profile) {
    final category = _latestCategory(profile.history);
    if (category == null) {
      if (profile.status == ProfileStatus.loading ||
          profile.status == ProfileStatus.initial) {
        return const Center(child: CircularProgressIndicator());
      }
      return _message(
        icon: Icons.monitor_heart_outlined,
        title: 'Belum ada data BMI',
        text:
            'Hitung BMI-mu lebih dulu agar rekomendasi makanan, aktivitas fisik, dan gaya hidup sesuai kategorimu.',
        actionLabel: 'Hitung BMI',
        onAction: () => context.go('/calculator'),
      );
    }
    return RecommendationScope(
      category: category,
      builder: (context, rec) => _content(context, category, rec),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileCubit>().state;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        toolbarHeight: 65,
        leadingWidth: 51,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _blue, size: 23),
          tooltip: 'Kembali',
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
        titleSpacing: 0,
        title: const FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text('Rekomendasi Gaya Hidup',
              style: TextStyle(
                  color: _ink, fontSize: 20, fontWeight: FontWeight.w800)),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 630),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 8),
                _bmiSummary(profile.history),
                const SizedBox(height: 16),
                _tabs(),
                const SizedBox(height: 16),
                Expanded(child: _body(profile)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
