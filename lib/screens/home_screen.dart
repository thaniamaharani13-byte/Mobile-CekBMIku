import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../blocs/auth/auth_bloc.dart';
import '../cubits/article/article_cubit.dart';
import '../widgets/article_image.dart';
import '../cubits/profile/profile_cubit.dart';
import '../models/models.dart';
import '../router/app_transitions.dart';
import '../services/goal_store.dart';
import '../widgets/welcome_bottom_sheet.dart';
import '../widgets/home_feature_tour.dart';

/// Beranda CekBMIku, bisa dilihat oleh pengunjung tanpa data pribadi.
/// Setelah onboarding, pop-up sambutan tampil satu kali.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.showWelcome = false,
    this.showTour = false,
  });

  final bool showWelcome;
  final bool showTour;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _ink = Color(0xFF192F52);
  static const _blue = Color(0xFF2962EF);
  static const _muted = Color(0xFF788BAB);
  static const _border = Color(0xFFDDE7F5);
  static const _wash = Color(0xFFEDF3FF);

  final _goalStore = GoalStore();
  BmiGoal? _targetRecord;
  final _ctaTourKey = GlobalKey();
  final _quickTourKey = GlobalKey();
  final _progressTourKey = GlobalKey();
  final _articlesTourKey = GlobalKey();
  OverlayEntry? _tourEntry;
  bool _tourStarted = false;
  String? _activeUserEmail;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthBloc>().state;
    final email = auth.isAuthenticated ? auth.user?.email : null;
    _activeUserEmail = email;
    if (email != null) {
      context.read<ProfileCubit>().load(email);
      _readGoal(email);
    }
    GoalStore.targetChanges.addListener(_onTargetChanged);
    _showRequestedIntro();
  }

  void _onTargetChanged() {
    if (!mounted) return;
    final auth = context.read<AuthBloc>().state;
    final email = auth.isAuthenticated ? auth.user?.email : null;
    if (email != null) unawaited(_readGoal(email));
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // GoRouter dapat memakai ulang State saat query parameter berubah.
    if ((!oldWidget.showWelcome && widget.showWelcome) ||
        (!oldWidget.showTour && widget.showTour)) {
      _showRequestedIntro();
    }
  }

  void _showRequestedIntro() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      // Beri waktu fade pembuka dan transisi halaman selesai lebih dulu,
      // supaya pop-up tidak berebut frame dengan pembangunan Beranda.
      await waitForRouteTransition(context);
      if (!mounted) return;
      if (widget.showWelcome) {
        await Future<void>.delayed(const Duration(milliseconds: 420));
        if (!mounted) return;
        unawaited(_showWelcomePopup());
      } else if (widget.showTour) {
        _startHomeTour();
      }
    });
  }

  Future<void> _showWelcomePopup() async {
    if (!mounted) return;
    // Onboarding selesai -> Beranda tamu -> popup Mulai Menjelajah.
    // Panduan BERANDA tampil segera setelah popup ditutup, TANPA login.
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isDismissible: false,
      enableDrag: false,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0xAA142442),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          14, 0, 14, MediaQuery.viewPaddingOf(sheetContext).bottom + 22,
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 470),
            child: WelcomeBottomSheet(
              onExplore: () => Navigator.of(sheetContext).pop(),
            ),
          ),
        ),
      ),
    );
    if (!mounted) return;
    // Setelah modal selesai menghilang, Overlay menyorot UI beranda tamu.
    await Future<void>.delayed(const Duration(milliseconds: 180));
    if (mounted) _startHomeTour();
  }

  void _startHomeTour() {
    if (!mounted || _tourStarted) return;
    _tourStarted = true;
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => HomeFeatureTour(
        targets: [
          _ctaTourKey,
          _quickTourKey,
          _progressTourKey,
          _articlesTourKey,
        ],
        onFinished: _finishHomeTour,
      ),
    );
    _tourEntry = entry;
    Overlay.of(context, rootOverlay: true).insert(entry);
  }

  void _finishHomeTour() {
    _tourEntry?.remove();
    _tourEntry?.dispose();
    _tourEntry = null;
    _tourStarted = false;
    // Hapus parameter welcome agar popup/panduan tidak muncul lagi saat
    // pengguna menavigasi kembali ke Beranda pada sesi yang sama.
    if (mounted) context.go('/home');
  }

  @override
  void dispose() {
    GoalStore.targetChanges.removeListener(_onTargetChanged);
    _tourEntry?.remove();
    _tourEntry?.dispose();
    super.dispose();
  }

  /// Satu pintu untuk seluruh fitur. Pengunjung hanya boleh melihat Beranda;
  /// jika belum masuk, buka Login terlebih dahulu sambil menyimpan tujuannya.
  void _openFeature(String destination) {
    final auth = context.read<AuthBloc>().state;
    if (!auth.isAuthenticated && !auth.isAdmin) {
      context.push('/login?redirect=${Uri.encodeComponent(destination)}');
      return;
    }
    context.push(destination);
  }

  Future<void> _readGoal(String email) async {
    final goal = await _goalStore.getTarget(email);
    if (mounted && context.read<AuthBloc>().state.user?.email == email) {
      setState(() => _targetRecord = goal);
    }
  }

  Future<void> _openTarget() async {
    final auth = context.read<AuthBloc>().state;
    if (!auth.isAuthenticated && !auth.isAdmin) {
      _openFeature('/target');
      return;
    }
    await context.push('/target');
    if (!mounted) return;
    final email = context.read<AuthBloc>().state.user?.email;
    if (email != null) await _readGoal(email);
  }

  String _date(DateTime date) {
    const months = ['Jan','Feb','Mar','Apr','Mei','Jun','Jul','Agu','Sep','Okt','Nov','Des'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _decimal(double value) => value.toStringAsFixed(1).replaceAll('.', ',');

  Widget _tile({
    required IconData icon,
    required String label,
    required VoidCallback action,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: action,
        borderRadius: BorderRadius.circular(13),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: _border),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: _blue, size: 23),
                const SizedBox(height: 10),
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 10.3,
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _latest(BmiResult? latest) {
    return InkWell(
      borderRadius: BorderRadius.circular(19),
      onTap: () => _openFeature('/history'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 19),
        decoration: BoxDecoration(color: _wash, borderRadius: BorderRadius.circular(19)),
        child: Row(
          children: [
            Container(
              width: 49, height: 49,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
              child: const Icon(Icons.monitor_heart_outlined, color: _blue, size: 27),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    latest == null ? 'BMI Terakhir' : 'BMI Terakhir · ${_date(latest.createdAt)}',
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: _muted, fontSize: 11),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    latest == null ? '–' : _decimal(latest.bmi),
                    style: const TextStyle(color: _blue, fontWeight: FontWeight.w800, fontSize: 28, height: 1.05),
                  ),
                  Container(width: 42, height: 2.5, color: _blue, margin: const EdgeInsets.only(top: 2)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(latest?.category ?? 'Belum ada data',
                      maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: _muted, fontSize: 11)),
                  const SizedBox(height: 5),
                  Text(latest == null ? 'Mulai cek BMI' : 'Pemeriksaan terakhir',
                      style: const TextStyle(color: _blue, fontSize: 10.5)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _callToAction() {
    return Container(
      decoration: BoxDecoration(border: Border.all(color: _border), borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: () => _openFeature('/calculator'),
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
          child: Row(
            children: [
              const Icon(Icons.balance_outlined, color: _blue, size: 26),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('Cek BMI Sekarang', style: TextStyle(color: _ink, fontSize: 13, fontWeight: FontWeight.w800)),
                    SizedBox(height: 4),
                    Text('Hitung indeks massa tubuh (BMI) dengan cepat dan mudah.',
                        style: TextStyle(color: _muted, fontSize: 10.5, height: 1.4)),
                  ],
                ),
              ),
              const SizedBox(width: 9),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                decoration: BoxDecoration(color: _wash, borderRadius: BorderRadius.circular(11)),
                child: const Text('Mulai Cek BMI', style: TextStyle(color: _blue, fontSize: 10, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _progress(List<BmiResult> history, BmiGoal? targetRecord) {
    final fraction = GoalStore.progressForTarget(history, targetRecord);
    final percent = (fraction * 100).round();
    return InkWell(
      onTap: () => _openFeature('/progress'),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(border: Border.all(color: _border), borderRadius: BorderRadius.circular(16)),
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.track_changes_outlined, color: _blue, size: 27),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(child: Text('Progres Menuju Target',
                        style: TextStyle(color: _ink, fontWeight: FontWeight.w800, fontSize: 15))),
                      Text('$percent%', style: const TextStyle(fontSize: 11, color: _blue)),
                      const SizedBox(width: 6),
                      const Icon(Icons.chevron_right, color: _blue, size: 18),
                    ],
                  ),
                  const SizedBox(height: 9),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: LinearProgressIndicator(value: fraction, minHeight: 7,
                      color: _blue, backgroundColor: const Color(0xFFDFE8F8)),
                  ),
                  const SizedBox(height: 11),
                  Text(
                    targetRecord == null ? 'Tetapkan target untuk memulai progresmu.'
                      : GoalStore.recordsSinceTarget(history, targetRecord).isEmpty
                        ? 'Cek BMI setelah menyimpan target untuk mulai melacak progres.'
                      : 'Target ${targetRecord.kind == GoalKind.weight ? 'berat' : 'BMI'} ${_decimal(targetRecord.value)} · progres ${(fraction * 100).round()}%.',
                    style: const TextStyle(color: _muted, fontSize: 10.5, height: 1.4),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openArticle(ArticleItem article) async {
    final destination = '/articles/${article.id}';
    if (!context.read<AuthBloc>().state.isAuthenticated &&
        !context.read<AuthBloc>().state.isAdmin) {
      _openFeature(destination);
      return;
    }
    final favorite = await context.push<bool>(destination, extra: article);
    if (favorite != null && mounted) {
      await context.read<ArticleCubit>().setFavorite(article.id, favorite);
    }
  }

  // Dua artikel terbaru dari database: tata letak sesuai referensi beranda.
  Widget _articles(ArticleState state) {
    final items = state.articles;
    if (items.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: _border),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(children: [
          const Icon(Icons.menu_book_outlined, color: _blue, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              state.status == ArticleStatus.loading
                  ? 'Memuat artikel...'
                  : 'Belum ada artikel. Artikel kesehatan dari admin akan muncul di sini.',
              style: const TextStyle(color: _muted, fontSize: 11.5, height: 1.45),
            ),
          ),
        ]),
      );
    }
    final first = items[0];
    final second = items.length > 1 ? items[1] : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          child: InkWell(
            borderRadius: BorderRadius.circular(15),
            onTap: () => _openArticle(first),
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                border: Border.all(color: _border),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ArticleImage(
                    article: first,
                    height: 119,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(13, 13, 13, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _tag(first.category),
                            Text('${first.readMinutes} menit baca',
                              style: const TextStyle(color: _muted, fontSize: 10)),
                          ],
                        ),
                        const SizedBox(height: 7),
                        Text(first.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: _ink, fontWeight: FontWeight.w800, fontSize: 13)),
                        const SizedBox(height: 6),
                        Text(first.description, maxLines: 2, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: _muted, height: 1.4, fontSize: 10.5)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (second != null) ...[
          const SizedBox(height: 12),
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            child: InkWell(
              borderRadius: BorderRadius.circular(15),
              onTap: () => _openArticle(second),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: _border),
                  borderRadius: BorderRadius.circular(15),
                ),
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(11),
                      child: ArticleImage(
                        article: second,
                        width: 70,
                        height: 72,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            _tag(second.category),
                            const SizedBox(width: 6),
                            Flexible(child: Text('${second.readMinutes} menit baca',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: _muted, fontSize: 9.5))),
                          ]),
                          const SizedBox(height: 5),
                          Text(second.title,
                            maxLines: 2, overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: _ink, fontSize: 12.3,
                              height: 1.25, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          Text(second.description,
                            maxLines: 2, overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: _muted, height: 1.35, fontSize: 10)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _tag(String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(color: _wash, borderRadius: BorderRadius.circular(20)),
    child: Text(label, style: const TextStyle(color: _blue, fontSize: 10, fontWeight: FontWeight.w600)),
  );

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileCubit>().state;
    final articles = context.watch<ArticleCubit>().state;
    final auth = context.watch<AuthBloc>().state;
    final guest = !auth.isAuthenticated && !auth.isAdmin;
    // HomeScreen bisa bertahan saat pengguna berpindah ke Login. Pastikan
    // data pribadi baru dimuat sesudah login berhasil, bukan saat guest.
    final loggedInEmail = auth.isAuthenticated ? auth.user?.email : null;
    if (_activeUserEmail != loggedInEmail) {
      _activeUserEmail = loggedInEmail;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() => _targetRecord = null);
        if (loggedInEmail != null) {
          context.read<ProfileCubit>().load(loggedInEmail);
          unawaited(_readGoal(loggedInEmail));
        }
      });
    }
    final history = guest ? <BmiResult>[] : ([
      ...profile.history.where((item) => item.userEmail == loggedInEmail),
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt)));
    final latest = history.isNotEmpty ? history.first : null;
    final displayedGoal = guest ? null : _targetRecord;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 630),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 36),
          children: [
            const Text('Halo, Sobat Sehat!', style: TextStyle(color: _muted, fontSize: 13)),
            const SizedBox(height: 5),
            const Text('Langkah kecil, lebih sehat.',
              style: TextStyle(color: _ink, fontSize: 23, fontWeight: FontWeight.w800, height: 1.15)),
            const SizedBox(height: 10),
            if (guest) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: const Color(0xFFF1F5FF),
                  border: Border.all(color: _border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Masuk atau daftar untuk menyimpan hasil BMI dan memantau progres kesehatanmu.',
                      style: TextStyle(color: _muted, fontSize: 11.5),
                    ),
                    const SizedBox(height: 9),
                    Row(children: [
                      Expanded(child: FilledButton(
                        onPressed: () => context.push('/login'),
                        style: FilledButton.styleFrom(backgroundColor: _blue),
                        child: const Text('Masuk'),
                      )),
                      const SizedBox(width: 8),
                      Expanded(child: OutlinedButton(
                        onPressed: () => context.push('/register'),
                        style: OutlinedButton.styleFrom(foregroundColor: _blue),
                        child: const Text('Daftar'),
                      )),
                    ]),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            // Kartu BMI dan tombol cek disatukan dalam panel gradasi
            // biru ke ungu, mengikuti tampilan referensi pengguna.
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Color(0xFF91B7FF), Color(0xFFB799FF)],
                ),
              ),
              child: Column(
                children: [
                  _latest(latest),
                  const SizedBox(height: 19),
                  KeyedSubtree(
                    key: _ctaTourKey,
                    child: Material(color: Colors.white, borderRadius: BorderRadius.circular(15),
                      child: _callToAction()),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const Text('Fitur Cepat', style: TextStyle(color: _ink, fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 11),
            KeyedSubtree(
              key: _quickTourKey,
              child: LayoutBuilder(
              builder: (context, constraints) {
                // Dua kolom pada HP sangat sempit; empat di ukuran biasa.
                // Tinggi item tetap menghindari RenderFlex overflow.
                final columns = constraints.maxWidth < 315 ? 2 : 4;
                return GridView.count(
                  crossAxisCount: columns,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 11,
                  crossAxisSpacing: 8,
                  mainAxisExtent: columns == 4 ? 92 : 102,
                  children: [
                _tile(icon: Icons.calculate_outlined, label: 'Kalkulator\nBMI', action: () => _openFeature('/calculator')),
                _tile(icon: Icons.description_outlined, label: 'Rekomendasi\nGaya Hidup', action: () => _openFeature('/recommendations')),
                _tile(icon: Icons.assignment_outlined, label: 'Riwayat', action: () => _openFeature('/history')),
                _tile(icon: Icons.bar_chart_outlined, label: 'Grafik\nPerkembangan', action: () => _openFeature('/progress')),
                _tile(icon: Icons.track_changes_outlined, label: 'Target BMI', action: _openTarget),
                _tile(icon: Icons.trending_up, label: 'ProgresBMIku', action: () => _openFeature('/progress')),
                _tile(icon: Icons.notifications_none_outlined, label: 'Pengingat', action: () => _openFeature('/reminders')),
                _tile(icon: Icons.person_outline, label: 'Profil', action: () => _openFeature('/profile')),
                  ],
                );
              },
              ),
            ),
            const SizedBox(height: 20),
            KeyedSubtree(key: _progressTourKey, child: _progress(history, displayedGoal)),
            const SizedBox(height: 16),
            KeyedSubtree(
              key: _articlesTourKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Expanded(child: Text('Artikel Terbaru',
                          style: TextStyle(color: _ink, fontWeight: FontWeight.w800, fontSize: 16))),
                      TextButton(
                        onPressed: () => _openFeature('/articles'),
                        style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 3)),
                        child: const Text('Lihat Semua ›', style: TextStyle(color: _blue, fontSize: 11)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  _articles(articles),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
