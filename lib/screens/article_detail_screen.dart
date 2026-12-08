import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_theme.dart';
import '../cubits/article/article_cubit.dart';
import '../models/models.dart';
import '../widgets/article_image.dart';
import '../widgets/common_widgets.dart';

class ArticleDetailScreen extends StatelessWidget {
  const ArticleDetailScreen({
    super.key,
    required this.articleId,
    this.initialArticle,
  });

  final String articleId;
  final ArticleItem? initialArticle;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ArticleCubit, ArticleState>(
      builder: (context, state) {
        final article = initialArticle ?? _findArticle(state.articles, articleId);

        if (article == null &&
            (state.status == ArticleStatus.initial ||
                state.status == ArticleStatus.loading)) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (article == null) {
          return const ArticleNotFoundScreen();
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF7F9FE),
          appBar: AppBar(
            backgroundColor: const Color(0xFFF7F9FE),
            surfaceTintColor: Colors.transparent,
            title: const Text('Detail Artikel'),
          ),
          body: PageWidth(
            maxWidth: 760,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: ArticleImage(
                    article: article,
                    height: 250,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  article.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: AppColors.darkBlue,
                      ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    alignment: WrapAlignment.center,
                    children: [
                      Chip(label: Text(article.category)),
                      if (article.topicCategory != null)
                        Chip(label: Text(article.topicCategory!)),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Center(
                  child: Text(
                    [
                      if (article.publishedAt != null) _date(article.publishedAt!),
                      '${article.readMinutes} menit baca',
                    ].join(' · '),
                    style: const TextStyle(color: Color(0xFF788BAB), fontSize: 11),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  article.description,
                  style: const TextStyle(height: 1.6),
                ),
                if (article.sourceUrl != null) ...[
                  const SizedBox(height: 28),
                  FilledButton.icon(
                    onPressed: () => _openArticleWebsite(context, article),
                    icon: const Icon(Icons.open_in_new, size: 18),
                    label: const Text('Baca Selengkapnya'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF2D2F45),
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text('Membuka sumber artikel di browser.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF788BAB), fontSize: 11)),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  static String _date(DateTime date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Future<void> _openArticleWebsite(BuildContext context, ArticleItem article) async {
    final url = article.sourceUrl;
    if (url == null || Uri.tryParse(url) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tautan artikel belum tersedia.')),
      );
      return;
    }
    try {
      final opened = await launchUrl(
        Uri.parse(url), mode: LaunchMode.externalApplication,
      );
      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak dapat membuka artikel. Periksa aplikasi browser.')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal membuka artikel. Periksa browser dan koneksi internet.')),
        );
      }
    }
  }

  ArticleItem? _findArticle(List<ArticleItem> articles, String id) {
    for (final article in articles) {
      if (article.id == id) return article;
    }
    return null;
  }
}

class ArticleNotFoundScreen extends StatelessWidget {
  const ArticleNotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Artikel')),
      body: Center(
        child: FilledButton(
          onPressed: () => context.go('/articles'),
          child: const Text('Artikel tidak ditemukan — kembali'),
        ),
      ),
    );
  }
}
