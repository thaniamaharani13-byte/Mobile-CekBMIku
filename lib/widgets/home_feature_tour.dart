import 'package:flutter/material.dart';

/// Tutorial beranda lima langkah. Semua sorotan adalah widget Flutter:
/// tidak ada gambar statis, perubahan data, atau plugin tambahan.
///
/// Target 1--4 diambil dari GlobalKey pada HomeScreen. Langkah kelima
/// menyorot bilah navigasi milik ShellScreen yang selalu berada di bawah.
class HomeFeatureTour extends StatefulWidget {
  const HomeFeatureTour({
    super.key,
    required this.targets,
    required this.onFinished,
  });

  final List<GlobalKey> targets;
  final VoidCallback onFinished;

  @override
  State<HomeFeatureTour> createState() => _HomeFeatureTourState();
}

class _HomeFeatureTourState extends State<HomeFeatureTour> {
  static const _blue = Color(0xFF2962EF);
  static const _ink = Color(0xFF192F52);
  static const _muted = Color(0xFF617697);

  static const _steps = <({String title, String description})>[
    (
      title: 'Mulai dari cek BMI',
      description:
          'Selamat datang! Ketuk Mulai Cek BMI, lalu isi tinggi dan berat badan untuk mengetahui indeks massa tubuhmu.',
    ),
    (
      title: 'Semua fitur lebih dekat',
      description:
          'Gunakan Fitur Cepat untuk membuka riwayat, grafik perkembangan, rekomendasi gaya hidup, dan pengingat.',
    ),
    (
      title: 'Pantau progres targetmu',
      description:
          'Tetapkan target berat badan, lalu pantau perkembangannya di kartu ini. Perbarui hasil pemeriksaan secara berkala.',
    ),
    (
      title: 'Temukan kebiasaan sehat',
      description:
          'Gulir Beranda untuk membaca tips nutrisi dan olahraga. Ketuk artikel untuk membaca selengkapnya.',
    ),
    (
      title: 'Berpindah dengan mudah',
      description:
          'Gunakan menu bawah untuk membuka Kalkulator, Riwayat, Target, dan Profil. Setelah tutorial, kamu siap mulai!',
    ),
  ];

  int _step = 0;
  bool _positionReady = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _goTo(0);
    });
  }

  Future<void> _goTo(int index) async {
    if (!mounted) return;
    setState(() {
      _step = index;
      _positionReady = false;
    });

    // Gulir konten sebelum menghitung sorotan, termasuk artikel yang berada
    // di bagian bawah Beranda. Jangan gulir navbar yang selalu tetap.
    if (index < widget.targets.length) {
      final targetContext = widget.targets[index].currentContext;
      if (targetContext != null) {
        try {
          if (index != 0) await Scrollable.ensureVisible(
            targetContext,
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeInOutCubic,
            alignment: switch (index) {
              0 => 0.12,
              1 => 0.42,
              2 => 0.43,
              _ => 0.48,
            },
            alignmentPolicy: ScrollPositionAlignmentPolicy.explicit,
          );
        } catch (_) {
          // Jika ukuran layar berubah ketika animasi berjalan, tetap lanjut.
        }
      }
    }
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) setState(() => _positionReady = true);
  }

  Rect _focusRect(BuildContext context, Size size) {
    if (_step == 4) {
      final bottomInset = MediaQuery.paddingOf(context).bottom;
      final height = 76.0 + bottomInset;
      return Rect.fromLTWH(12, size.height - height, size.width - 24, height - 4);
    }
    final targetContext = widget.targets[_step].currentContext;
    final target = targetContext?.findRenderObject();
    final overlay = context.findRenderObject();
    if (target is RenderBox && target.hasSize && overlay is RenderBox) {
      final origin = target.localToGlobal(Offset.zero) - overlay.localToGlobal(Offset.zero);
      return (origin & target.size).inflate(5);
    }
    return Rect.fromLTWH(16, size.height * 0.38, size.width - 32, 80);
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final focus = _positionReady
              ? _focusRect(context, size)
              : Rect.fromLTWH(0, 0, 0, 0);
          final safeTop = MediaQuery.paddingOf(context).top + 12;
          final safeBottom = MediaQuery.paddingOf(context).bottom + 12;
          const cardApproxHeight = 238.0;
          final availableBelow = size.height - focus.bottom - safeBottom;
          final availableAbove = focus.top - safeTop;

          // Pilih sisi yang ruangnya cukup; jangan sampai kartu tutorial
          // menabrak status bar atau navigasi sistem pada HP yang kecil.
          final placeBelow = _step == 0
              ? availableBelow >= cardApproxHeight + 14
              : availableAbove < cardApproxHeight + 14 &&
                  availableBelow > availableAbove;
          final proposedTop = placeBelow
              ? focus.bottom + 14
              : focus.top - cardApproxHeight - 14;
          final maxTop = (size.height - safeBottom - cardApproxHeight)
              .clamp(safeTop, size.height);
          final cardTop = proposedTop.clamp(safeTop, maxTop).toDouble();

          return Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {},
                  child: CustomPaint(
                    painter: _TourShadePainter(_positionReady ? focus : null),
                  ),
                ),
              ),
              if (_positionReady)
                Positioned(
                  top: cardTop,
                  left: 24,
                  right: 24,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: 410,
                        maxHeight: size.height - safeTop - safeBottom,
                      ),
                      child: SingleChildScrollView(
                        child: _card(context),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _card(BuildContext context) {
    final last = _step == _steps.length - 1;
    final step = _steps[_step];
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        boxShadow: const [
          BoxShadow(color: Color(0x2821345C), blurRadius: 22, offset: Offset(0, 9)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'KENALI BERANDA · ${_step + 1}/${_steps.length}',
                  style: const TextStyle(
                    color: _blue, fontSize: 10.5, fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(7),
                onTap: widget.onFinished,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                  child: Text('Lewati', style: TextStyle(color: _muted, fontSize: 11)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(step.title,
              style: const TextStyle(
                  color: _ink, fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(step.description,
              style: const TextStyle(color: _muted, fontSize: 12.5, height: 1.45)),
          const SizedBox(height: 15),
          Row(
            children: [
              ...List.generate(
                _steps.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 4),
                  width: i == _step ? 20 : 7,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == _step ? _blue : const Color(0xFFD4E0F5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const Spacer(),
              if (_step > 0) ...[
                TextButton(
                  onPressed: () => _goTo(_step - 1),
                  style: TextButton.styleFrom(
                    backgroundColor: const Color(0xFFEEF4FF),
                    padding: const EdgeInsets.symmetric(horizontal: 13),
                    foregroundColor: _blue,
                  ),
                  child: const Text('Kembali'),
                ),
                const SizedBox(width: 7),
              ],
              FilledButton(
                onPressed: last ? widget.onFinished : () => _goTo(_step + 1),
                style: FilledButton.styleFrom(
                  backgroundColor: _blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 17),
                  minimumSize: const Size(80, 42),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(last ? 'Selesai' : 'Lanjut'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TourShadePainter extends CustomPainter {
  const _TourShadePainter(this.focus);

  final Rect? focus;

  @override
  void paint(Canvas canvas, Size size) {
    final full = Path()..addRect(Offset.zero & size);
    if (focus == null || focus!.isEmpty) {
      canvas.drawPath(full, Paint()..color = const Color(0xAF122344));
      return;
    }
    final safeFocus = focus!.intersect(Offset.zero & size);
    if (safeFocus.isEmpty) {
      canvas.drawPath(full, Paint()..color = const Color(0xAF122344));
      return;
    }
    final cutout = RRect.fromRectAndRadius(
      safeFocus, const Radius.circular(15),
    );
    final hole = Path()..addRRect(cutout);
    final scrim = Path.combine(PathOperation.difference, full, hole);
    canvas.drawPath(scrim, Paint()..color = const Color(0xAF122344));
    canvas.drawRRect(
      cutout,
      Paint()
        ..color = const Color(0xFF3774FF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.1,
    );
  }

  @override
  bool shouldRepaint(covariant _TourShadePainter oldDelegate) =>
      oldDelegate.focus != focus;
}
