import 'package:flutter/material.dart';

import '../models/models.dart';

/// Gambar artikel: memakai gambar yang diunggah admin bila ada, dan gambar
/// bawaan aplikasi bila tidak ada atau gagal dimuat.
class ArticleImage extends StatelessWidget {
  const ArticleImage({
    super.key,
    required this.article,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  final ArticleItem article;
  final double? width;
  final double? height;
  final BoxFit fit;

  static const _blue = Color(0xFF2962EF);
  static const _wash = Color(0xFFEEF3FF);

  Widget _placeholder() => Container(
        width: width,
        height: height,
        color: _wash,
        child: const Icon(Icons.menu_book_outlined, color: _blue),
      );

  Widget _asset() => Image.asset(
        article.image,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stack) => _placeholder(),
      );

  @override
  Widget build(BuildContext context) {
    final url = article.imageUrl;
    if (url == null || url.isEmpty) return _asset();
    return Image.network(
      url,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stack) => _asset(),
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : _placeholder(),
    );
  }
}
