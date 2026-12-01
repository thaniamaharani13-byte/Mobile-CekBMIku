import 'package:flutter/material.dart';

/// Pop-up sambutan di atas Beranda setelah onboarding CekBMIku.
/// Komponen scrollable dan memiliki tinggi maksimal agar aman di emulator kecil.
class WelcomeBottomSheet extends StatelessWidget {
  const WelcomeBottomSheet({
    super.key,
    required this.onExplore,
  });

  final VoidCallback onExplore;

  static const _blue = Color(0xFF2962EF);
  static const _ink = Color(0xFF192F52);
  static const _muted = Color(0xFF788BAB);

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(27)),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: height * 0.76),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 15, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 43,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFE4E7EE),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              const SizedBox(height: 17),
              const _WelcomeIllustration(),
              const SizedBox(height: 17),
              const Text(
                'Selamat datang di CekBMIku!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 23,
                  height: 1.18,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Kenali bagian-bagian Beranda melalui panduan singkat 5 langkah. Untuk memakai Kalkulator, Riwayat, Target, dan fitur lainnya, kamu perlu masuk atau daftar terlebih dahulu.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: _muted,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: onExplore,
                  style: FilledButton.styleFrom(
                    backgroundColor: _blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(19),
                    ),
                  ),
                  child: const Text(
                    'Mulai Menjelajah',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ilustrasi mini-aplikasi berbasis widget Flutter (tanpa aset tambahan).
/// Dirancang serasi dengan gradasi biru-ungu dan kartu Beranda CekBMIku.
class _WelcomeIllustration extends StatelessWidget {
  const _WelcomeIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 304,
      height: 240,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 225,
            height: 205,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFE3EEFF), Color(0xFFDCD5FF)],
              ),
            ),
          ),
          const Positioned(
            top: 30, left: 10,
            child: _Bubble(icon: Icons.favorite_border_rounded,
                color: Color(0xFF2962EF)),
          ),
          const Positioned(
            right: 9, top: 42,
            child: _Bubble(icon: Icons.monitor_heart_outlined,
                color: Color(0xFF21B69A)),
          ),
          Transform.rotate(
            angle: -0.09,
            child: Container(
              width: 161,
              height: 221,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFF172F61),
                borderRadius: BorderRadius.circular(27),
                boxShadow: const [
                  BoxShadow(color: Color(0x3B1F427A), blurRadius: 17,
                      offset: Offset(0, 11)),
                ],
              ),
              child: Container(
                padding: const EdgeInsets.fromLTRB(11, 8, 11, 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 32,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFF223860),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 13),
                    const Row(
                      children: [
                        Icon(Icons.favorite_rounded, size: 13,
                            color: Color(0xFF2962EF)),
                        SizedBox(width: 5),
                        Text('CekBMIku', style: TextStyle(fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF192F52))),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECF3FF),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Hasil BMI', style: TextStyle(fontSize: 9,
                            color: Color(0xFF7D90B2))),
                          SizedBox(height: 6),
                          Row(children: [
                            Text('22,5', style: TextStyle(fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF2962EF))),
                            Spacer(),
                            Text('Normal', style: TextStyle(fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF198E78))),
                          ]),
                          SizedBox(height: 10),
                          _MiniBmiScale(),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Row(children: [
                      Icon(Icons.track_changes_rounded, size: 14,
                        color: Color(0xFF2962EF)),
                      SizedBox(width: 5),
                      Text('Target sehatmu', style: TextStyle(
                        fontSize: 10, fontWeight: FontWeight.w800,
                        color: Color(0xFF192F52))),
                    ]),
                    const SizedBox(height: 7),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: const LinearProgressIndicator(
                        value: 0.58,
                        minHeight: 6,
                        color: Color(0xFF2962EF),
                        backgroundColor: Color(0xFFDFE8F8),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Positioned(
            bottom: 9, right: 0,
            child: _Bubble(icon: Icons.check_circle_outline_rounded,
                color: Color(0xFF21B69A)),
          ),
          const Positioned(
            bottom: 20, left: 0,
            child: _Bubble(icon: Icons.menu_book_outlined,
                color: Color(0xFF8A6BE8)),
          ),
        ],
      ),
    );
  }
}

class _MiniBmiScale extends StatelessWidget {
  const _MiniBmiScale();

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(5),
    child: const SizedBox(
      height: 6,
      child: Row(children: [
        Expanded(child: ColoredBox(color: Color(0xFF8EBFF9))),
        Expanded(child: ColoredBox(color: Color(0xFF55D3AA))),
        Expanded(child: ColoredBox(color: Color(0xFFFFD77F))),
        Expanded(child: ColoredBox(color: Color(0xFFF69AAA))),
      ]),
    ),
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      width: 46,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [
          BoxShadow(color: Color(0x16152A52), blurRadius: 12,
              offset: Offset(0, 4)),
        ],
      ),
      child: Icon(icon, size: 25, color: color),
    );
  }
}
