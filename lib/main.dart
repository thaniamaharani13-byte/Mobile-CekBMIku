import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'blocs/auth/auth_bloc.dart';
import 'blocs/bmi/bmi_bloc.dart';
import 'core/app_theme.dart';
import 'cubits/admin/admin_cubit.dart';
import 'cubits/article/article_cubit.dart';
import 'cubits/notification/notification_cubit.dart';
import 'cubits/feedback/feedback_cubit.dart';
import 'cubits/profile/profile_cubit.dart';
import 'cubits/register/register_cubit.dart';
import 'router/app_router.dart';
import 'services/local_store.dart';
import 'services/push_service.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Render aplikasi lebih dulu. Menunggu plugin/penyimpanan sebelum runApp()
  // dapat menyebabkan emulator hanya menampilkan wallpaper/layar kosong.
  final store = LocalStore();
  final authBloc = AuthBloc(store);
  final appRouter = AppRouter(authBloc);

  debugPrint('CEKBMI STARTUP: runApp dipanggil');
  runApp(
    CekBmikuApp(
      store: store,
      authBloc: authBloc,
      appRouter: appRouter,
    ),
  );
}

/// Struktur aplikasi dan semua route tetap seperti sebelumnya.
/// Pada beberapa emulator Android 15/16, immersiveSticky sewaktu startup
/// dapat mengganggu peluncuran jendela aplikasi. Gunakan edgeToEdge yang aman.
class CekBmikuApp extends StatefulWidget {
  const CekBmikuApp({
    super.key,
    required this.store,
    required this.authBloc,
    required this.appRouter,
  });

  final LocalStore store;
  final AuthBloc authBloc;
  final AppRouter appRouter;

  @override
  State<CekBmikuApp> createState() => _CekBmikuAppState();
}

class _CekBmikuAppState extends State<CekBmikuApp>
    with WidgetsBindingObserver {
  Timer? _restoreBarsTimer;
  bool _wasKeyboardVisible = false;
  late Future<void> _startup;
  bool _splashFinished = false;
  bool _onboardingFinished = false;
  bool _savingOnboarding = false;
  late final ArticleCubit _articleCubit;
  late final NotificationCubit _notificationCubit;
  StreamSubscription<AuthState>? _pushAuthSub;
  Map<String, dynamic>? _pendingPush;
  bool _appStageReady = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _articleCubit = ArticleCubit(widget.store);
    _notificationCubit = NotificationCubit(
      widget.authBloc,
      onNewNotices: () => unawaited(_refreshArticles()),
    );
    _pushAuthSub = widget.authBloc.stream.listen(_syncPushAuth);
    _startup = _initializeApp();
    unawaited(_initializePush());

    // Pengaturan sistem tidak boleh menahan tampilnya frame pertama.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_applySafeSystemUi());
    });
  }

  Future<void> _initializeApp() async {
    debugPrint('CEKBMI STARTUP: menyiapkan data lokal');
    try {
      await widget.store.seed().timeout(const Duration(seconds: 25));
      debugPrint('CEKBMI STARTUP: data lokal siap');
      final result = widget.authBloc.stream.firstWhere(
            (state) => state.status != AuthStatus.initial &&
            state.status != AuthStatus.loading,
      );
      widget.authBloc.add(const AuthAppStarted());
      final auth = await result;
      if (auth.status == AuthStatus.failure) {
        throw StateError(auth.message ?? 'Sesi belum dapat diperiksa.');
      }
      _onboardingFinished = auth.isAuthenticated || auth.isAdmin ||
          await widget.store.hasCompletedOnboarding();
      widget.appRouter.showWelcomeOnStart = !_onboardingFinished;
      debugPrint('CEKBMI STARTUP: autentikasi selesai');
      unawaited(_refreshArticles());
    } catch (error, stackTrace) {
      debugPrint('CEKBMI STARTUP ERROR: $error');
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    }
  }

  // Firebase tidak boleh menghalangi pemulihan sesi atau startup aplikasi.
  Future<void> _initializePush() async {
    try {
      await PushService.instance.init(
        onForegroundMessage: () {
          unawaited(_notificationCubit.refresh(announce: false));
          unawaited(_refreshArticles());
        },
        onOpen: _handlePushOpen,
      );
      if (mounted) _syncPushAuth(widget.authBloc.state);
    } catch (error) {
      debugPrint('CEKBMI PUSH: inisialisasi gagal: $error');
    }
  }

  void _syncPushAuth(AuthState auth) {
    // Loading/failure sementara bukan logout. Jangan membatalkan token FCM.
    if (auth.isAuthenticated) {
      unawaited(PushService.instance.setLoggedIn(true));
    } else if (auth.status == AuthStatus.guest || auth.isAdmin) {
      unawaited(PushService.instance.setLoggedIn(false));
    }
  }

  Future<void> _refreshArticles() async {
    if (!mounted || _articleCubit.isClosed) return;
    try {
      await _articleCubit.load(silent: true);
    } catch (error) {
      debugPrint('CEKBMI: penyegaran artikel gagal: $error');
    }
  }

  void _handlePushOpen(Map<String, dynamic> data) {
    if (!mounted) return;
    _pendingPush = data;
    if (_appStageReady) _openPendingPush();
  }

  Future<void> _openPendingPush() async {
    final data = _pendingPush;
    if (data == null || !mounted || !_appStageReady) return;
    _pendingPush = null;
    final id = '${data['article_id'] ?? ''}'.trim();
    final target = RegExp(r'^\d+$').hasMatch(id)
        ? '/articles/$id'
        : '/notifications';
    await _refreshArticles();
    if (mounted) widget.appRouter.router.push(target);
  }

  Future<void> _applySafeSystemUi() async {
    try {
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    } catch (error) {
      debugPrint('CEKBMI: konfigurasi bilah sistem dilewati: $error');
    }
  }

  @override
  void didChangeMetrics() {
    final keyboardVisible = WidgetsBinding.instance.platformDispatcher.views
        .any((view) => view.viewInsets.bottom > 0);
    if (keyboardVisible) {
      _restoreBarsTimer?.cancel();
    } else if (_wasKeyboardVisible) {
      _restoreBarsTimer?.cancel();
      _restoreBarsTimer = Timer(const Duration(milliseconds: 1200), () {
        if (mounted) unawaited(_applySafeSystemUi());
      });
    }
    _wasKeyboardVisible = keyboardVisible;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_applySafeSystemUi());
      unawaited(_initializePush());
      unawaited(_notificationCubit.refresh(announce: !PushService.instance.active));
      unawaited(_refreshArticles());
    }
  }

  @override
  void dispose() {
    _restoreBarsTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_pushAuthSub?.cancel());
    unawaited(_notificationCubit.close());
    unawaited(_articleCubit.close());
    super.dispose();
  }

  /// Perpindahan Splash -> Pengenalan -> Aplikasi memakai fade, bukan
  /// potongan langsung. Tahap lama tetap utuh (tidak ikut memudar) selama
  /// tahap baru muncul di atasnya, sehingga tidak ada kilatan latar kosong.
  Widget _animatedStage(Widget stage) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 420),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: const Threshold(0),
      transitionBuilder: (child, animation) =>
          FadeTransition(opacity: animation, child: child),
      // Widget akar belum berada di bawah Directionality (baru disediakan oleh
      // MaterialApp di bawahnya), jadi alignment harus non-direksional.
      layoutBuilder: (currentChild, previousChildren) => Stack(
        alignment: Alignment.topLeft,
        fit: StackFit.expand,
        children: <Widget>[
          ...previousChildren,
          if (currentChild != null) currentChild,
        ],
      ),
      child: stage,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _startup,
      builder: (context, snapshot) => _animatedStage(_buildStage(snapshot)),
    );
  }

  Widget _buildStage(AsyncSnapshot<void> snapshot) {
    // Splash minimum 5,5 detik. Jika data lokal belum siap, logo
    // terakhir tetap tampil agar tidak terjadi layar kosong.
    if (!_splashFinished ||
        snapshot.connectionState != ConnectionState.done) {
      return MaterialApp(
        key: const ValueKey('stage-splash'),
        debugShowCheckedModeBanner: false,
        home: SplashScreen(
          onFinished: () {
            if (!mounted || _splashFinished) return;
            setState(() => _splashFinished = true);
          },
        ),
      );
    }

    if (snapshot.hasError) {
      return MaterialApp(
        key: const ValueKey('stage-error'),
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: Colors.white,
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline,
                      size: 44, color: Color(0xFF2962EF)),
                  const SizedBox(height: 16),
                  const Text('CekBMIku belum dapat memuat data atau memeriksa sesi. Periksa koneksi server lalu coba lagi.',
                      textAlign: TextAlign.center),
                  const SizedBox(height: 14),
                  FilledButton(
                    onPressed: () {
                      setState(() => _startup = _initializeApp());
                    },
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Pengenalan hanya sekali; sesi yang dipulihkan langsung ke aplikasi.
    if (!_onboardingFinished) {
      return MaterialApp(
        key: const ValueKey('stage-onboarding'),
        title: 'CekBMIku',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: OnboardingScreen(
          onFinished: () async {
            if (!mounted || _onboardingFinished || _savingOnboarding) return;
            _savingOnboarding = true;
            try {
              await widget.store.completeOnboarding();
              if (mounted) setState(() => _onboardingFinished = true);
            } catch (error) {
              // Tetap izinkan masuk pada sesi ini jika penyimpanan gagal.
              debugPrint('CEKBMI: status onboarding tidak tersimpan: $error');
              if (mounted) setState(() => _onboardingFinished = true);
            } finally {
              _savingOnboarding = false;
            }
          },
        ),
      );
    }

    debugPrint('CEKBMI STARTUP: membuka halaman aplikasi');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _appStageReady = true;
      _openPendingPush();
    });
    return KeyedSubtree(
      key: const ValueKey('stage-app'),
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: widget.authBloc),
          BlocProvider(create: (_) => RegisterCubit(widget.store)),
          BlocProvider(create: (_) => BmiBloc(widget.store)),
          BlocProvider(create: (_) => ProfileCubit(widget.store)),
          BlocProvider.value(value: _articleCubit),
          BlocProvider.value(value: _notificationCubit),
          BlocProvider(create: (_) => FeedbackCubit(widget.store)),
          BlocProvider(create: (_) => AdminCubit(widget.store)),
        ],
        child: MaterialApp.router(
          title: 'CekBMIku',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          routerConfig: widget.appRouter.router,
        ),
      ),
    );
  }
}
