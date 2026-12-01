import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Intro singkat: logo putih, lalu warna naik dari bawah dengan efek gelembung.
/// Seluruh animasi memakai widget Flutter bawaan, tanpa plugin tambahan.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const Color _background = Color(0xFF5982FF);

  /// Gambar yang segera tampil sesudah splash (Pengenalan dan Beranda).
  /// Dimuat ke cache selagi splash berjalan supaya perpindahan halaman
  /// berikutnya tidak tersendat oleh proses decode gambar.
  static const List<String> _warmUpAssets = <String>[
    'assets/images/cekbmiku_logo_mark.png',
    'assets/images/editorial/article_01.jpg',
    'assets/images/banner_tentang_kami.jpg',
    'assets/images/profile.png',
    'assets/images/logo.png',
    'assets/images/editorial/article_02.jpg',
    'assets/images/editorial/article_03.jpg',
    'assets/images/editorial/article_04.jpg',
    'assets/images/editorial/article_05.jpg',
    'assets/images/editorial/article_06.jpg',
    'assets/images/editorial/article_07.jpg',
    'assets/images/editorial/article_08.jpg',
    'assets/images/editorial/article_09.jpg',
    'assets/images/editorial/article_10.jpg',
    'assets/images/editorial/article_11.jpg',
    'assets/images/editorial/article_12.jpg',
  ];

  late final AnimationController _animation;
  bool _warmUpStarted = false;

  @override
  void initState() {
    super.initState();
    _animation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5500),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          widget.onFinished();
        }
      });
    _animation.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_warmUpStarted) return;
    _warmUpStarted = true;
    _warmUpImages();
  }

  Future<void> _warmUpImages() async {
    // Biarkan beberapa frame pertama splash tampil mulus dulu.
    await Future<void>.delayed(const Duration(milliseconds: 500));
    for (final path in _warmUpAssets) {
      if (!mounted) return;
      try {
        await precacheImage(AssetImage(path), context);
      } catch (_) {
        // Gagal memuat-awal tidak boleh mengganggu alur aplikasi.
      }
      // Satu gambar per giliran agar animasi splash tidak ikut terhambat.
      await Future<void>.delayed(const Duration(milliseconds: 40));
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = math.min(
      180.0,
      math.max(124.0, MediaQuery.sizeOf(context).width * 0.36),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: _background,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: _background,
        body: Center(
          child: Semantics(
            label: 'Memuat CekBMIku',
            child: SizedBox(
              width: width,
              height: width * 181 / 149,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/splash_logo_white.png',
                    fit: BoxFit.fill,
                    filterQuality: FilterQuality.high,
                  ),
                  AnimatedBuilder(
                    animation: _animation,
                    child: Image.asset(
                      'assets/images/splash_logo_color.png',
                      fit: BoxFit.fill,
                      filterQuality: FilterQuality.high,
                    ),
                    builder: (context, child) {
                      // Diam sejenak pada logo putih, isi warna dari bawah,
                      // kemudian tahan logo berwarna sebelum pindah halaman.
                      final fraction =
                          ((_animation.value - 0.12) / 0.75)
                              .clamp(0.0, 1.0)
                              .toDouble();
                      final progress = Curves.easeInOutSine.transform(fraction);
                      return ClipPath(
                        clipper: _BubbleFillClipper(
                          progress: progress,
                          phase: _animation.value,
                        ),
                        child: child,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Klip bergelombang dan gelembung kecil pada tepi warna yang naik.
class _BubbleFillClipper extends CustomClipper<Path> {
  const _BubbleFillClipper({
    required this.progress,
    required this.phase,
  });

  final double progress;
  final double phase;

  @override
  Path getClip(Size size) {
    if (progress <= 0) return Path();
    if (progress >= 1) {
      return Path()..addRect(Offset.zero & size);
    }

    final surface = size.height * (1 - progress);
    final amplitude = 3.0 * math.sin(progress * math.pi);
    final path = Path()..moveTo(0, surface);

    for (double x = 0; x <= size.width; x += 3) {
      final wave = math.sin(
        (x / size.width * 2 * math.pi) + (phase * 4 * math.pi),
      );
      path.lineTo(x, surface + wave * amplitude);
    }

    path
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    // Gelembung kecil terpisah tepat di atas batas warna.
    for (var i = 0; i < 5; i++) {
      final x = size.width * (0.16 + i * 0.17);
      final rise = 6.0 + 13.0 * ((phase * 2 + i * 0.27) % 1);
      final y = surface - rise;
      if (y > 3 && y < size.height - 3) {
        path.addOval(
          Rect.fromCircle(
            center: Offset(x, y),
            radius: 2.0 + (i % 3) * 1.4,
          ),
        );
      }
    }
    return path;
  }

  @override
  bool shouldReclip(covariant _BubbleFillClipper oldClipper) =>
      progress != oldClipper.progress || phase != oldClipper.phase;
}
