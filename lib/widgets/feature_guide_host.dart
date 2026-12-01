import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../router/app_transitions.dart';

/// Deskripsi satu langkah panduan yang menyorot komponen asli halaman.
class FeatureGuideStep {
  const FeatureGuideStep({
    required this.target,
    required this.title,
    required this.description,
  });

  final GlobalKey target;
  final String title;
  final String description;
}

/// Panduan fitur setelah login. Tidak mengubah navigasi ataupun data aplikasi.
///
/// Menggunakan root Overlay agar sorotan dan kartu panduan tidak terpotong oleh
/// body Scaffold/ListView. Panduan muncul satu kali per fitur untuk setiap
/// akun; v2 sengaja memakai kunci berbeda agar pengguna versi lama tetap bisa
/// melihat panduan yang sebelumnya tidak berhasil tampil.
class FeatureGuideHost extends StatefulWidget {
  const FeatureGuideHost({
    super.key,
    required this.child,
    required this.featureId,
    required this.email,
    required this.steps,
    this.enabled = true,
  });

  final Widget child;
  final String featureId;
  final String? email;
  final List<FeatureGuideStep> steps;
  final bool enabled;

  @override
  State<FeatureGuideHost> createState() => _FeatureGuideHostState();
}

class _FeatureGuideHostState extends State<FeatureGuideHost>
    with WidgetsBindingObserver {
  static const _blue = Color(0xFF2962EF);
  static const _ink = Color(0xFF192F52);
  static const _muted = Color(0xFF617697);

  OverlayEntry? _overlay;
  int _index = 0;
  int _generation = 0;
  bool _active = false;

  String? get _account {
    final email = widget.email?.trim().toLowerCase();
    if (!widget.enabled || email == null || email.isEmpty ||
        widget.steps.isEmpty) return null;
    return email;
  }

  String _preferenceKey(String account) =>
      'cekbmiku_feature_guide_v2_${widget.featureId}_${Uri.encodeComponent(account)}';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkAfterLayout();
  }

  @override
  void didUpdateWidget(covariant FeatureGuideHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.email != widget.email ||
        oldWidget.enabled != widget.enabled ||
        oldWidget.featureId != widget.featureId) {
      _generation++;
      _removeOverlay();
      _checkAfterLayout();
    }
  }

  @override
  void didChangeMetrics() {
    // Rotasi perangkat, resize emulator atau munculnya keyboard.
    _refreshOverlay();
  }

  void _checkAfterLayout() {
    final account = _account;
    if (account == null) return; // Tamu tidak pernah melihat panduan fitur.
    final token = _generation;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || token != _generation || account != _account) return;
      try {
        final prefs = await SharedPreferences.getInstance();
        if (!mounted || token != _generation || account != _account) return;
        if (prefs.getBool(_preferenceKey(account)) == true) return;
      } catch (error) {
        // Panduan tetap dicoba walaupun preferensi tidak tersedia.
        debugPrint('CEKBMI PANDUAN: gagal membaca status: $error');
      }
      // Jangan mengukur posisi sorotan saat halaman masih bertransisi.
      if (!mounted) return;
      await waitForRouteTransition(context);
      if (mounted && token == _generation && account == _account) {
        await _showStep(0, token: token);
      }
    });
  }

  Future<void> _showStep(int next, {int? token}) async {
    if (!mounted || _account == null ||
        next < 0 || next >= widget.steps.length) return;
    final request = token ?? _generation;
    _index = next;

    // Gulir ListView supaya form/grafik/tombol yang dijelaskan terlihat.
    final targetContext = widget.steps[next].target.currentContext;
    if (targetContext != null) {
      try {
        await Scrollable.ensureVisible(
          targetContext,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeInOutCubic,
          alignment: 0.32,
          alignmentPolicy: ScrollPositionAlignmentPolicy.explicit,
        );
      } catch (error) {
        debugPrint('CEKBMI PANDUAN: sorotan tidak bisa digulir: $error');
      }
    }
    if (!mounted || request != _generation || _account == null) return;

    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || request != _generation || _account == null) return;

    if (_overlay == null) {
      _overlay = OverlayEntry(builder: _buildOverlay);
      Overlay.of(context, rootOverlay: true).insert(_overlay!);
    }
    _active = true;
    _refreshOverlay();
  }

  void _refreshOverlay() {
    if (_active && _overlay != null) _overlay!.markNeedsBuild();
  }

  void _removeOverlay() {
    _active = false;
    _overlay?.remove();
    _overlay?.dispose();
    _overlay = null;
  }

  Future<void> _finish() async {
    if (!_active) return;
    final account = _account;
    final key = account == null ? null : _preferenceKey(account);
    _generation++; // Batalkan callback langkah yang masih berjalan.
    _removeOverlay();
    if (key == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, true);
    } catch (error) {
      debugPrint('CEKBMI PANDUAN: gagal menyimpan status: $error');
    }
  }

  Rect? _focusRect(Size viewport) {
    if (!_active || widget.steps.isEmpty) return null;
    final render = widget.steps[_index].target.currentContext
        ?.findRenderObject();
    if (render is! RenderBox || !render.attached || !render.hasSize) {
      return null;
    }
    final global = render.localToGlobal(Offset.zero);
    if (!global.dx.isFinite || !global.dy.isFinite) return null;
    final rect = (global & render.size).inflate(4);
    final clipped = rect.intersect(Offset.zero & viewport);
    return clipped.isEmpty ? null : clipped;
  }

  Widget _buildOverlay(BuildContext overlayContext) {
    return Positioned.fill(
      child: Material(
        color: Colors.transparent,
        child: LayoutBuilder(builder: (context, constraints) {
          final size = constraints.biggest;
          final safe = MediaQuery.paddingOf(context);
          final focus = _focusRect(size);
          final viewBottom = size.height - safe.bottom - 13;
          final viewTop = safe.top + 12;
          final cardHeight = (widget.steps[_index].description.length > 125
              ? 244.0 : 225.0);
          final topSpace = (focus?.top ?? size.height * .5) - viewTop;
          final bottomSpace = viewBottom -
              (focus?.bottom ?? size.height * .5);
          final cardBelow = bottomSpace >= cardHeight + 12 ||
              (bottomSpace > topSpace && bottomSpace > 165);
          final preferredTop = cardBelow
              ? (focus?.bottom ?? size.height * .45) + 15
              : (focus?.top ?? size.height * .55) - cardHeight - 15;
          final maxTop = (viewBottom - cardHeight)
              .clamp(viewTop, size.height);
          final top = preferredTop.clamp(viewTop, maxTop).toDouble();
          final arrowX = (focus?.center.dx ?? size.width / 2)
              .clamp(32.0, size.width - 32).toDouble();
          return Stack(children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {},
                child: CustomPaint(painter: _FeatureShadePainter(focus)),
              ),
            ),
            Positioned(
              top: top,
              left: 22,
              right: 22,
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 430,
                    maxHeight: (viewBottom - viewTop).clamp(100.0, size.height).toDouble(),
                  ),
                  child: SingleChildScrollView(child: _guideCard()),
                ),
              ),
            ),
            // Segitiga putih yang menunjuk bagian fitur yang sedang disorot.
            if (focus != null)
              Positioned(
                top: cardBelow ? top - 9 : top + cardHeight - 2,
                left: arrowX - 10,
                child: CustomPaint(
                  size: const Size(20, 11),
                  painter: _GuideArrowPainter(pointUp: cardBelow),
                ),
              ),
          ]);
        }),
      ),
    );
  }

  Widget _guideCard() {
    final step = widget.steps[_index];
    final last = _index == widget.steps.length - 1;
    final prefix = switch (widget.featureId) {
      'calculator' => 'KENALI KALKULATOR',
      'history' => 'KENALI RIWAYAT',
      'target' => 'KENALI TARGET BMI',
      'profile' => 'KENALI PROFIL',
      _ => 'PANDUAN FITUR',
    };
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 17, 20, 19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        boxShadow: const [
          BoxShadow(color: Color(0x2B132F56), blurRadius: 20,
              offset: Offset(0, 8)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: Text('$prefix · ${_index + 1}/${widget.steps.length}',
                style: const TextStyle(fontSize: 11,
                    fontWeight: FontWeight.w800, color: _blue))),
            InkWell(
              onTap: _finish,
              borderRadius: BorderRadius.circular(6),
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Text('Lewati', style: TextStyle(
                    color: _muted, fontSize: 12)),
              ),
            ),
          ]),
          const SizedBox(height: 10),
          Text(step.title, style: const TextStyle(color: _ink,
              fontSize: 19, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          Text(step.description, style: const TextStyle(
              color: _muted, fontSize: 13, height: 1.5)),
          const SizedBox(height: 16),
          Row(children: [
            ...List.generate(widget.steps.length, (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.only(right: 4),
              width: i == _index ? 20 : 7,
              height: 7,
              decoration: BoxDecoration(
                color: i == _index ? _blue : const Color(0xFFD1DEF4),
                borderRadius: BorderRadius.circular(8),
              ),
            )),
            const Spacer(),
            if (_index > 0) ...[
              TextButton(
                onPressed: () => _showStep(_index - 1),
                style: TextButton.styleFrom(
                  backgroundColor: const Color(0xFFEEF4FF),
                  foregroundColor: _blue,
                ),
                child: const Text('Kembali'),
              ),
              const SizedBox(width: 6),
            ],
            FilledButton(
              onPressed: last ? _finish : () => _showStep(_index + 1),
              style: FilledButton.styleFrom(
                backgroundColor: _blue,
                foregroundColor: Colors.white,
                minimumSize: const Size(91, 42),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              child: Text(last
                  ? (widget.steps.length == 1 ? 'Mengerti' : 'Selesai')
                  : 'Lanjut'),
            ),
          ]),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Jika halaman diperbarui (mis. sesudah riwayat selesai dimuat), posisi
    // sorotan ikut diperbarui tanpa menampilkan ulang panduan.
    if (_active) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _refreshOverlay();
      });
    }
    return widget.child;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _generation++;
    _removeOverlay();
    super.dispose();
  }
}

class _FeatureShadePainter extends CustomPainter {
  const _FeatureShadePainter(this.focus);
  final Rect? focus;

  @override
  void paint(Canvas canvas, Size size) {
    final background = Path()..addRect(Offset.zero & size);
    if (focus != null && !focus!.isEmpty) {
      final hole = RRect.fromRectAndRadius(
          focus!, const Radius.circular(12));
      final shaded = Path.combine(PathOperation.difference,
          background, Path()..addRRect(hole));
      canvas.drawPath(shaded, Paint()..color = const Color(0xAD142A4D));
      canvas.drawRRect(hole, Paint()
        ..color = const Color(0xFF3875FF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2);
    } else {
      canvas.drawPath(background, Paint()..color = const Color(0xAD142A4D));
    }
  }

  @override
  bool shouldRepaint(covariant _FeatureShadePainter old) =>
      old.focus != focus;
}

class _GuideArrowPainter extends CustomPainter {
  const _GuideArrowPainter({required this.pointUp});
  final bool pointUp;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    if (pointUp) {
      path.moveTo(size.width / 2, 0);
      path.lineTo(size.width, size.height);
      path.lineTo(0, size.height);
    } else {
      path.moveTo(0, 0);
      path.lineTo(size.width, 0);
      path.lineTo(size.width / 2, size.height);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _GuideArrowPainter old) =>
      old.pointUp != pointUp;
}
