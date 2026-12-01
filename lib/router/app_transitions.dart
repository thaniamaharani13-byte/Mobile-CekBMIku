import 'dart:async';

import 'package:flutter/cupertino.dart' show CupertinoPageTransition;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Pusat transisi halaman CekBMIku.
///
/// Hanya mengatur GERAKAN perpindahan halaman. Isi dan tampilan setiap layar
/// tidak disentuh sama sekali.
///
/// Tiga jenis transisi:
/// - [slide]: halaman detail / layar penuh. Masuk dari kanan dengan efek
///   paralaks pada halaman di bawahnya (gerak dari kurva bawaan Flutter).
///   Hanya memakai transformasi, sehingga ringan dan tidak memicu saveLayer.
/// - [fade]: halaman akar yang menggantikan seluruh tumpukan (kerangka
///   navbar dan Admin). Muncul dengan fade dan tetap ikut bergeser halus
///   ketika ditimpa halaman detail.
/// - [tab]: perpindahan antar tab di dalam ShellScreen. Crossfade singkat di
///   atas latar putih, sehingga halaman lama tidak tembus pandang. Tidak ada
///   pergeseran posisi, jadi sorotan panduan fitur selalu tepat sasaran.
class AppTransitions {
  const AppTransitions._();

  static const Duration _slideIn = Duration(milliseconds: 380);
  static const Duration _slideOut = Duration(milliseconds: 320);
  static const Duration _fadeIn = Duration(milliseconds: 260);
  static const Duration _fadeOut = Duration(milliseconds: 220);
  static const Duration _tabIn = Duration(milliseconds: 220);
  static const Duration _tabOut = Duration(milliseconds: 180);

  /// Latar yang sama dengan Scaffold milik ShellScreen.
  static const Color _shellBackground = Colors.white;

  static CustomTransitionPage<void> slide(GoRouterState state, Widget child) {
    return CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: _slideIn,
      reverseTransitionDuration: _slideOut,
      transitionsBuilder: _slideBuilder,
    );
  }

  static CustomTransitionPage<void> fade(GoRouterState state, Widget child) {
    return CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: _fadeIn,
      reverseTransitionDuration: _fadeOut,
      transitionsBuilder: _fadeBuilder,
    );
  }

  static CustomTransitionPage<void> tab(GoRouterState state, Widget child) {
    return CustomTransitionPage<void>(
      key: state.pageKey,
      // Layar tab tidak punya latar sendiri. Tanpa ini halaman lama terlihat
      // menembus halaman baru selama transisi.
      child: ColoredBox(color: _shellBackground, child: child),
      transitionDuration: _tabIn,
      reverseTransitionDuration: _tabOut,
      transitionsBuilder: _tabBuilder,
    );
  }

  static Widget _slideBuilder(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return CupertinoPageTransition(
      primaryRouteAnimation: animation,
      secondaryRouteAnimation: secondaryAnimation,
      linearTransition: false,
      child: child,
    );
  }

  static Widget _fadeBuilder(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // Ketika halaman detail meluncur masuk, halaman akar bergeser sepertiga
    // lebar layar agar serasi dengan transisi [slide].
    final parallax = secondaryAnimation.drive(
      Tween<Offset>(begin: Offset.zero, end: const Offset(-1.0 / 3.0, 0.0))
          .chain(CurveTween(curve: Curves.linearToEaseOut)),
    );
    return SlideTransition(
      position: parallax,
      textDirection: Directionality.of(context),
      child: FadeTransition(
        opacity: animation.drive(CurveTween(curve: Curves.easeOut)),
        child: child,
      ),
    );
  }

  static Widget _tabBuilder(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(
      opacity: animation.drive(CurveTween(curve: Curves.easeOut)),
      child: child,
    );
  }
}

/// Menunggu animasi perpindahan halaman yang memuat [context] selesai.
///
/// Dipakai oleh pop-up dan panduan yang tidak boleh muncul atau mengukur posisi
/// komponen ketika halaman masih bergerak. Selalu kembali paling lambat setelah
/// [timeout], supaya alur tidak pernah macet.
Future<void> waitForRouteTransition(
  BuildContext context, {
  Duration timeout = const Duration(milliseconds: 900),
}) async {
  final animation = ModalRoute.of(context)?.animation;
  if (animation == null || animation.status == AnimationStatus.completed) {
    return;
  }

  final done = Completer<void>();
  void listener(AnimationStatus status) {
    if (status == AnimationStatus.completed ||
        status == AnimationStatus.dismissed) {
      if (!done.isCompleted) done.complete();
    }
  }

  animation.addStatusListener(listener);
  try {
    await done.future.timeout(timeout, onTimeout: () {});
  } finally {
    animation.removeStatusListener(listener);
  }
}
