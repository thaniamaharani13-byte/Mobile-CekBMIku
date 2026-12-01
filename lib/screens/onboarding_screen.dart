import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Pengenalan fitur CekBMIku. Urutan: Splash -> Onboarding -> Beranda + pop-up.
/// Tidak memakai plugin, penyimpanan, maupun aset eksternal baru.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _accent = Color(0xFF315FEF);
  static const _slides = <_IntroSlide>[
    _IntroSlide(
      title: 'Kenali BMI tubuhmu\ndalam hitungan detik',
      subtitle:
          'Masukkan tinggi dan berat badan untuk melihat hasil BMI beserta kategorinya.',
    ),
    _IntroSlide(
      title: 'Temukan inspirasi\nhidup lebih sehat',
      subtitle:
          'Jelajahi artikel kesehatan dan rekomendasi gaya hidup untuk keseharianmu.',
    ),
    _IntroSlide(
      title: 'Tentukan target,\njalani prosesnya',
      subtitle:
          'Atur berat badan tujuan, tanggal mulai, dan batas pencapaian targetmu.',
    ),
    _IntroSlide(
      title: 'Pantau progresmu\nsetiap langkah',
      subtitle:
          'Lihat riwayat BMI, perkembangan menuju target, dan pengingat pemeriksaan.',
    ),
    _IntroSlide(
      title: 'Mulai perjalanan sehatmu\nbersama CekBMIku',
      subtitle:
          'Cek BMI, temukan inspirasi sehat, dan pantau targetmu dalam satu aplikasi.',
    ),
  ];

  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _finished = false;

  void _finish() {
    if (_finished) return;
    _finished = true;
    widget.onFinished();
  }

  Future<void> _next() async {
    if (_currentPage == _slides.length - 1) {
      _finish();
      return;
    }
    await _pageController.nextPage(
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOutCubic,
    );
  }

  // Lewati fitur pengenalan, namun tetap tampilkan layar penutup
  // sebelum membuka Beranda dan pop-up Mulai Menjelajah.
  void _skipToReady() {
    // Jangan melompati halaman "Mulai". Gunakan jumpToPage agar tombol
    // Mulai langsung aktif bahkan setelah pengguna menekan Lewati cepat.
    if (_finished || _currentPage == _slides.length - 1) return;
    final readyIndex = _slides.length - 1;
    if (_pageController.hasClients) {
      _pageController.jumpToPage(readyIndex);
    }
    if (mounted) setState(() => _currentPage = readyIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final last = _currentPage == _slides.length - 1;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Color(0xFF2349CA),
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: _accent,
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF102E75),
                Color(0xFF2359CE),
                Color(0xFF507BFF),
                Color(0xFF8269E9),
              ],
              stops: [0.0, 0.35, 0.72, 1.0],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        height: 39,
                        width: 39,
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Image.asset(
                          'assets/images/cekbmiku_logo_mark.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'CekBMIku',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.1,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0x26FFFFFF),
                          border: Border.all(color: const Color(0x55FFFFFF)),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const Text(
                          'Kenalan dulu, yuk!',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _slides.length,
                      onPageChanged: (index) =>
                          setState(() => _currentPage = index),
                      itemBuilder: (context, index) =>
                          index == _slides.length - 1
                              ? _ReadyPage(slide: _slides[index])
                              : _IntroPage(
                                  slide: _slides[index],
                                  index: index,
                                ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_slides.length, (index) {
                      final active = index == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOut,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 30 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: active
                              ? Colors.white
                              : const Color(0x77FFFFFF),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _next,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF2359CE),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            last ? 'Mulai' : 'Selanjutnya',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 9),
                          const Icon(Icons.arrow_forward_rounded, size: 21),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 7),
                  SizedBox(
                    height: 43,
                    child: last
                        ? const SizedBox.shrink()
                        : TextButton(
                            onPressed: _skipToReady,
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.white,
                            ),
                            child: const Text(
                              'Lewati',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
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

class _IntroSlide {
  const _IntroSlide({required this.title, required this.subtitle});

  final String title;
  final String subtitle;
}

class _IntroPage extends StatelessWidget {
  const _IntroPage({required this.slide, required this.index});

  final _IntroSlide slide;
  final int index;

  @override
  Widget build(BuildContext context) {
    final small = MediaQuery.sizeOf(context).height < 700;
    return Column(
      children: [
        Expanded(
          child: Center(
            child: FittedBox(
              fit: BoxFit.contain,
              child: SizedBox(
                width: 345,
                height: 352,
                child: _IntroIllustration(index: index),
              ),
            ),
          ),
        ),
        SizedBox(height: small ? 10 : 20),
        Text(
          slide.title,
          textAlign: TextAlign.center,
          maxLines: 2,
          style: TextStyle(
            color: Colors.white,
            fontSize: small ? 23 : 27,
            height: 1.25,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          slide.subtitle,
          textAlign: TextAlign.center,
          maxLines: 3,
          style: const TextStyle(
            color: Color(0xE5FFFFFF),
            fontSize: 14,
            height: 1.5,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 4),
      ],
    );
  }
}

/// Layar penutup seperti halaman Mulai pada referensi, dengan ilustrasi
/// dan pesan yang khusus menggambarkan fitur CekBMIku.
class _ReadyPage extends StatelessWidget {
  const _ReadyPage({required this.slide});

  final _IntroSlide slide;

  @override
  Widget build(BuildContext context) {
    final small = MediaQuery.sizeOf(context).height < 700;
    return Column(
      children: [
        Expanded(
          child: Center(
            child: FittedBox(
              fit: BoxFit.contain,
              child: const SizedBox(
                width: 345,
                height: 370,
                child: _ReadyIllustration(),
              ),
            ),
          ),
        ),
        SizedBox(height: small ? 10 : 20),
        Text(
          slide.title,
          textAlign: TextAlign.center,
          maxLines: 2,
          style: TextStyle(
            color: Colors.white,
            fontSize: small ? 23 : 27,
            height: 1.25,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          slide.subtitle,
          textAlign: TextAlign.center,
          maxLines: 3,
          style: const TextStyle(
            color: Color(0xE5FFFFFF),
            fontSize: 14,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 4),
      ],
    );
  }
}

class _ReadyIllustration extends StatelessWidget {
  const _ReadyIllustration();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          top: 28,
          left: 30,
          width: 280,
          height: 280,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0x25FFFFFF),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0x40FFFFFF)),
            ),
          ),
        ),
        Positioned(
          left: 63,
          top: 9,
          child: Transform.rotate(
            angle: -math.pi / 33,
            child: const _ReadyPhone(),
          ),
        ),
        Positioned(
          left: 4,
          top: 81,
          child: const _FloatingIcon(
            icon: Icons.monitor_heart_outlined,
            foreground: Color(0xFF3065EF),
            background: Colors.white,
            size: 59,
          ),
        ),
        Positioned(
          right: 2,
          top: 62,
          child: Transform.rotate(
            angle: math.pi / 15,
            child: const _FloatingIcon(
              icon: Icons.menu_book_rounded,
              foreground: Color(0xFFFFB34F),
              background: Colors.white,
              size: 61,
            ),
          ),
        ),
        Positioned(
          bottom: 36,
          left: 8,
          child: Transform.rotate(
            angle: -math.pi / 14,
            child: const _FloatingIcon(
              icon: Icons.track_changes_outlined,
              foreground: Color(0xFF2CC4A6),
              background: Colors.white,
              size: 61,
            ),
          ),
        ),
        Positioned(
          bottom: 27,
          right: 4,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFEFFFFA),
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(color: Color(0x29152B58), blurRadius: 15, offset: Offset(0, 8)),
              ],
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle_rounded, color: Color(0xFF18AE89), size: 19),
                SizedBox(width: 6),
                Text('Siap lebih sehat!',
                  style: TextStyle(color: Color(0xFF173955), fontSize: 11, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Mockup ilustratif, bukan formulir aktif, agar halaman penutup tetap ringan.
class _ReadyPhone extends StatelessWidget {
  const _ReadyPhone();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 228,
      height: 335,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: const Color(0xFF122D63),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(color: Color(0x66102163), blurRadius: 25, offset: Offset(0, 13)),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(13, 11, 13, 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF7FAFF),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                height: 4,
                width: 45,
                decoration: BoxDecoration(
                  color: const Color(0xFF1F3458),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Row(
              children: [
                Icon(Icons.favorite_rounded, color: Color(0xFF3569E9), size: 17),
                SizedBox(width: 5),
                Text('CekBMIku', style: TextStyle(
                  color: Color(0xFF193456), fontSize: 12, fontWeight: FontWeight.w900)),
                Spacer(),
                Icon(Icons.notifications_none_rounded, color: Color(0xFF7B8FB1), size: 18),
              ],
            ),
            const SizedBox(height: 15),
            const Text('Lebih sehat setiap hari',
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w900,
                color: Color(0xFF1B3459))),
            const SizedBox(height: 12),
            _feature(Icons.monitor_heart_outlined, 'Cek BMI',
              'Kenali kategori tubuhmu', const Color(0xFF2E67E9)),
            const SizedBox(height: 8),
            _feature(Icons.menu_book_outlined, 'Artikel Sehat',
              'Tips dan inspirasi harian', const Color(0xFFFFB34F)),
            const SizedBox(height: 8),
            _feature(Icons.track_changes_rounded, 'Target & Progres',
              'Pantau langkah kecilmu', const Color(0xFF28BFA4)),
            const Spacer(),
            const _FakeButton(label: 'CekBMIku'),
          ],
        ),
      ),
    );
  }

  Widget _feature(IconData icon, String title, String subtitle, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2EAF7)),
      ),
      child: Row(
        children: [
          Container(
            height: 32,
            width: 32,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, color: color, size: 19),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFF1C3E65),
                    fontWeight: FontWeight.w800, fontSize: 10.5)),
                const SizedBox(height: 3),
                Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFF8494AD), fontSize: 9.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IntroIllustration extends StatelessWidget {
  const _IntroIllustration({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    const cBlue = Color(0xFF2F67F2);
    const cTeal = Color(0xFF2CC7AE);
    const cPurple = Color(0xFFAD82FF);
    const cOrange = Color(0xFFFFB758);
    final icons = [
      Icons.favorite_outline_rounded,
      Icons.menu_book_rounded,
      Icons.flag_outlined,
      Icons.insights_rounded,
    ];
    final iconColors = [cTeal, cOrange, cPurple, cTeal];

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 18,
          right: 18,
          top: 23,
          bottom: 12,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0x1FFFFFFF),
              border: Border.all(color: const Color(0x33FFFFFF), width: 1.5),
            ),
          ),
        ),
        Positioned(
          left: 4,
          top: 116,
          child: Container(
            width: 55,
            height: 55,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0x2AFFFFFF),
            ),
          ),
        ),
        Positioned(
          right: 5,
          bottom: 56,
          child: Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0x2AFFFFFF),
            ),
          ),
        ),
        Positioned(
          left: 67,
          top: 6,
          child: Transform.rotate(
            angle: -math.pi / 34,
            child: _MockPhone(index: index),
          ),
        ),
        Positioned(
          top: 51,
          right: 4,
          child: Transform.rotate(
            angle: math.pi / 14,
            child: _FloatingIcon(
              icon: icons[index],
              foreground: iconColors[index],
              background: Colors.white,
              size: 57,
            ),
          ),
        ),
        Positioned(
          left: 7,
          bottom: 57,
          child: Transform.rotate(
            angle: -math.pi / 17,
            child: _FloatingIcon(
              icon: index == 0
                  ? Icons.monitor_heart_outlined
                  : index == 1
                      ? Icons.restaurant_menu_rounded
                      : index == 2
                          ? Icons.calendar_month_rounded
                          : Icons.notifications_active_outlined,
              foreground: cBlue,
              background: const Color(0xFFEFF3FF),
              size: 62,
            ),
          ),
        ),
        Positioned(
          right: 7,
          bottom: 45,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFEFFFFA),
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(color: Color(0x290C215E), blurRadius: 15, offset: Offset(0, 8)),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle_rounded, color: Color(0xFF18AD88), size: 17),
                const SizedBox(width: 5),
                Text(
                  ['BMI', 'Sehat', 'Target', 'Progres'][index],
                  style: const TextStyle(
                    color: Color(0xFF143C58),
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FloatingIcon extends StatelessWidget {
  const _FloatingIcon({
    required this.icon,
    required this.foreground,
    required this.background,
    required this.size,
  });

  final IconData icon;
  final Color foreground;
  final Color background;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(19),
        boxShadow: const [
          BoxShadow(color: Color(0x440C1D5A), blurRadius: 18, offset: Offset(0, 10)),
        ],
      ),
      child: Icon(icon, color: foreground, size: 29),
    );
  }
}

class _MockPhone extends StatelessWidget {
  const _MockPhone({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 224,
      height: 342,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: const Color(0xFF122D63),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(color: Color(0x66102163), blurRadius: 27, offset: Offset(0, 17)),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF7FAFF),
          borderRadius: BorderRadius.circular(22),
        ),
        padding: const EdgeInsets.fromLTRB(13, 10, 13, 11),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 43,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFF1F3458),
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ),
            const SizedBox(height: 13),
            Row(
              children: [
                const Icon(Icons.favorite_rounded, color: Color(0xFF3569E9), size: 18),
                const SizedBox(width: 5),
                const Text(
                  'CekBMIku',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF183454),
                  ),
                ),
                const Spacer(),
                const Icon(Icons.notifications_none_rounded,
                    color: Color(0xFF6B80A4), size: 17),
              ],
            ),
            const SizedBox(height: 13),
            Expanded(child: _body()),
          ],
        ),
      ),
    );
  }

  Widget _body() {
    switch (index) {
      case 0:
        return _bmiBody();
      case 1:
        return _articlesBody();
      case 2:
        return _targetBody();
      default:
        return _progressBody();
    }
  }

  Widget _bmiBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Contoh Hasil BMI', style: _MockText.heading),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFEAF1FF),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('22,5',
                      style: TextStyle(fontSize: 37, height: 1.0, color: Color(0xFF2D67E9), fontWeight: FontWeight.w900)),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                    decoration: BoxDecoration(color: const Color(0xFFCCF2E8), borderRadius: BorderRadius.circular(20)),
                    child: const Text('Normal', style: TextStyle(color: Color(0xFF057A60), fontSize: 10, fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text('Indeks Massa Tubuh', style: _MockText.caption),
              const SizedBox(height: 13),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: const Row(children: [
                  _Segment(Color(0xFF89BDFE), 2),
                  _Segment(Color(0xFF40CDA7), 3),
                  _Segment(Color(0xFFFFCB73), 2),
                  _Segment(Color(0xFFF595A5), 2),
                ]),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const Row(children: [
          Expanded(child: _MiniValue(label: 'Tinggi Badan', value: '170 cm')),
          SizedBox(width: 7),
          Expanded(child: _MiniValue(label: 'Berat Badan', value: '65 kg')),
        ]),
        const Spacer(),
        const _FakeButton(label: 'Hitung BMI'),
      ],
    );
  }

  Widget _articlesBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Inspirasi Sehat', style: _MockText.heading),
        const SizedBox(height: 9),
        ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: Image.asset(
            'assets/images/editorial/article_01.jpg',
            width: double.infinity,
            height: 83,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(height: 8),
        const Text('Tips Menjaga Berat Badan Ideal',
            style: TextStyle(color: Color(0xFF1B3356), fontSize: 12, fontWeight: FontWeight.w800)),
        const SizedBox(height: 5),
        const Text('Pola makan seimbang dan aktivitas fisik.',
            style: _MockText.caption),
        const Spacer(),
        Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(color: const Color(0xFFEAF1FF), borderRadius: BorderRadius.circular(14)),
          child: const Row(children: [
            Icon(Icons.spa_outlined, color: Color(0xFF2F67F2), size: 21),
            SizedBox(width: 9),
            Expanded(child: Text('Rekomendasi Gaya Hidup',
                style: TextStyle(color: Color(0xFF234678), fontSize: 11, fontWeight: FontWeight.w800))),
            Icon(Icons.chevron_right_rounded, color: Color(0xFF2F67F2), size: 18),
          ]),
        ),
      ],
    );
  }

  Widget _targetBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Target BMIku', style: _MockText.heading),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: const Color(0xFFEAF1FF), borderRadius: BorderRadius.circular(13)),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Target Berat Badan', style: _MockText.caption),
            SizedBox(height: 5),
            Text('60 kg', style: TextStyle(fontSize: 29, fontWeight: FontWeight.w900, color: Color(0xFF2F67F2))),
          ]),
        ),
        const SizedBox(height: 10),
        const _DateField(label: 'Tanggal Mulai'),
        const SizedBox(height: 8),
        const _DateField(label: 'Batas Pencapaian Target'),
        const Spacer(),
        const _FakeButton(label: 'Simpan Target'),
      ],
    );
  }

  Widget _progressBody() {
    const heights = <double>[37, 62, 45, 84, 70, 105];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Contoh Progres', style: _MockText.heading),
        const SizedBox(height: 9),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: const Color(0xFFEAF1FF), borderRadius: BorderRadius.circular(14)),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Menuju Target', style: _MockText.caption),
            SizedBox(height: 7),
            Row(children: [
              Text('75%', style: TextStyle(color: Color(0xFF2F67F2), fontWeight: FontWeight.w900, fontSize: 24)),
              Spacer(),
              Icon(Icons.trending_up_rounded, color: Color(0xFF20B99C), size: 22),
            ]),
            SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.all(Radius.circular(6)),
              child: LinearProgressIndicator(
                value: 0.75,
                backgroundColor: Color(0xFFC9D9FF),
                valueColor: AlwaysStoppedAnimation(Color(0xFF2F67F2)),
                minHeight: 7,
              ),
            ),
          ]),
        ),
        const SizedBox(height: 13),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(heights.length, (i) {
            return Container(
              width: 19,
              height: heights[i] * 0.57,
              decoration: BoxDecoration(
                color: i == 5 ? const Color(0xFF37C7AA) : const Color(0xFF99B9FF),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(7)),
              ),
            );
          }),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(color: const Color(0xFFEAF1FF), borderRadius: BorderRadius.circular(12)),
          child: const Row(children: [
            Icon(Icons.notifications_active_outlined, color: Color(0xFF2F67F2), size: 18),
            SizedBox(width: 7),
            Text('Pengingat cek BMI', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF214574))),
          ]),
        ),
      ],
    );
  }
}

class _MockText {
  static const heading = TextStyle(
    color: Color(0xFF1B3459),
    fontSize: 15,
    fontWeight: FontWeight.w900,
  );
  static const caption = TextStyle(
    color: Color(0xFF7587A6),
    fontSize: 10,
    height: 1.35,
  );
}

class _Segment extends StatelessWidget {
  const _Segment(this.color, this.flex);
  final Color color;
  final int flex;

  @override
  Widget build(BuildContext context) => Expanded(
        flex: flex,
        child: Container(height: 8, color: color),
      );
}

class _MiniValue extends StatelessWidget {
  const _MiniValue({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: const Color(0xFFE3EAF8)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: _MockText.caption, maxLines: 1),
        const SizedBox(height: 3),
        Text(value, style: const TextStyle(color: Color(0xFF20406A), fontSize: 12, fontWeight: FontWeight.w800)),
      ]),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(11), border: Border.all(color: const Color(0xFFDDE6F5))),
      child: Row(children: [
        const Icon(Icons.calendar_month_outlined, color: Color(0xFF3670EE), size: 16),
        const SizedBox(width: 7),
        Text(label, style: const TextStyle(color: Color(0xFF7286A6), fontSize: 10, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

class _FakeButton extends StatelessWidget {
  const _FakeButton({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 31,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: const Color(0xFF2F67F2), borderRadius: BorderRadius.circular(10)),
      child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
    );
  }
}
