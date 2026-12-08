import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../cubits/article/article_cubit.dart';
import '../models/models.dart';
import '../widgets/article_image.dart';

/// Halaman "Semua Artikel" mandiri tanpa navbar bawah, sesuai desain UI.
/// Daftar diambil dari database (artikel berstatus published dari admin).
class ArticleScreen extends StatefulWidget {
  const ArticleScreen({super.key});

  @override
  State<ArticleScreen> createState() => _ArticleScreenState();
}

class _ArticleScreenState extends State<ArticleScreen> {

  static const _ink = Color(0xFF192F52);
  static const _blue = Color(0xFF2962EF);
  static const _muted = Color(0xFF788BAB);
  static const _border = Color(0xFFDDE7F5);
  static const _wash = Color(0xFFEEF3FF);

  @override
  void initState() {
    super.initState();
    // Ambil artikel terbaru (mis. yang baru dipublikasikan admin).
    context.read<ArticleCubit>().load(silent: true);
  }

  static String _date(DateTime date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Future<void> _openDetail(BuildContext context, ArticleItem article) async {
    final result = await context.push<bool>(
      '/articles/${article.id}', extra: article,
    );
    if (result != null && context.mounted) {
      await context.read<ArticleCubit>().setFavorite(article.id, result);
    }
  }

  Widget _articleCard(BuildContext context, ArticleItem article, bool favorite) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: () => _openDetail(context, article),
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: _border),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: ArticleImage(
                  article: article, width: 87, height: 99, fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: _wash, borderRadius: BorderRadius.circular(20)),
                        child: Text(article.category,
                          style: const TextStyle(color: _blue, fontSize: 10, fontWeight: FontWeight.w600)),
                      ),
                      if (favorite) ...[
                        const SizedBox(width: 5),
                        const Icon(Icons.favorite, color: Color(0xFFE85A85), size: 14),
                      ],
                    ]),
                    const SizedBox(height: 5),
                    Text(article.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: _ink, fontSize: 12.4, height: 1.32, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 5),
                    Text(article.description, maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: _muted, fontSize: 10.4, height: 1.38)),
                    const SizedBox(height: 7),
                    Text(
                      [
                        if (article.publishedAt != null) _date(article.publishedAt!),
                        '${article.readMinutes} menit baca',
                      ].join(' · '),
                      style: const TextStyle(color: _muted, fontSize: 9.7)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _empty(ArticleStatus status) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 70, 8, 20),
    child: Column(children: [
      Container(
        width: 89, height: 89,
        decoration: BoxDecoration(color: _wash, borderRadius: BorderRadius.circular(27)),
        child: const Icon(Icons.menu_book_outlined, color: _blue, size: 42),
      ),
      const SizedBox(height: 19),
      Text(status == ArticleStatus.loading ? 'Memuat artikel...' : 'Belum ada artikel',
        style: const TextStyle(color: _ink, fontWeight: FontWeight.w800, fontSize: 18)),
      const SizedBox(height: 9),
      const Text('Artikel kesehatan dari admin akan muncul di sini. Tarik ke bawah untuk memuat ulang.',
        textAlign: TextAlign.center,
        style: TextStyle(color: _muted, fontSize: 12.2, height: 1.5)),
    ]),
  );

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ArticleCubit>().state;
    final articles = state.articles;
    final favoriteIds = state.favoriteIds;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
          icon: const Icon(Icons.arrow_back, color: _blue, size: 21),
          tooltip: 'Kembali ke Beranda',
        ),
        titleSpacing: 0,
        title: const Text('Semua Artikel',
          style: TextStyle(color: _ink, fontSize: 20, fontWeight: FontWeight.w800)),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 630),
          child: RefreshIndicator(
            onRefresh: () => context.read<ArticleCubit>().load(silent: true),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(24, 6, 24, 30),
              children: [
                const Text('Bacaan untuk hidup lebih sehat',
                  style: TextStyle(color: _ink, fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 5),
                const Text('Kenali tubuhmu lewat tips BMI, nutrisi, dan aktivitas fisik sehari-hari.',
                  style: TextStyle(color: _muted, fontSize: 11.6, height: 1.45)),
                const SizedBox(height: 22),
                if (articles.isEmpty)
                  _empty(state.status)
                else ...[
                  Text('${articles.length} artikel untukmu',
                    style: const TextStyle(color: _muted, fontSize: 11.5)),
                  const SizedBox(height: 11),
                  ...articles.map((article) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _articleCard(context, article, favoriteIds.contains(article.id)),
                  )),
                  const SizedBox(height: 6),
                  const Center(child: Text('Kamu sudah melihat semua artikel.',
                    style: TextStyle(color: _muted, fontSize: 10.5))),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
