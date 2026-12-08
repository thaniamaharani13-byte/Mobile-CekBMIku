import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../blocs/auth/auth_bloc.dart';
import '../models/models.dart';
import '../screens/admin_screen.dart';
import '../screens/article_detail_screen.dart';
import '../screens/article_screen.dart';
import '../screens/edit_profile_screen.dart';
import '../screens/feedback_screen.dart';
import '../screens/home_screen.dart';
import '../screens/bmi_calculator_screen.dart';
import '../screens/bmi_history_screen.dart';
import '../screens/health_feature_screen.dart';
import '../screens/login_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/lifestyle_recommendations_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/register_screen.dart';
import '../screens/result_screen.dart';
import '../screens/bmi_reminder_screen.dart';
import '../screens/target_bmi_screen.dart';
import '../screens/shell_screen.dart';
import 'app_transitions.dart';
import 'go_router_refresh_stream.dart';

class AppRouter {
  AppRouter(this.authBloc);

  final AuthBloc authBloc;
  // Diatur saat startup, sebelum GoRouter dibangun.
  bool showWelcomeOnStart = true;

  late final GoRouter router = GoRouter(
    initialLocation: authBloc.state.isAdmin
        ? '/admin'
        : (authBloc.state.isAuthenticated || !showWelcomeOnStart
            ? '/home'
            : '/home?welcome=1'),
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    redirect: _redirect,
    routes: [
      // Transisi halaman diatur terpusat di app_transitions.dart:
      // slide = halaman detail/layar penuh, fade = halaman akar,
      // tab = perpindahan antar menu di dalam ShellScreen.
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) =>
            AppTransitions.slide(state, const LoginScreen()),
      ),
      GoRoute(
        path: '/register',
        pageBuilder: (context, state) =>
            AppTransitions.slide(state, const RegisterScreen()),
      ),
      ShellRoute(
        pageBuilder: (context, state, child) => AppTransitions.fade(
          state,
          ShellScreen(
            location: state.uri.path,
            child: child,
          ),
        ),
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (context, state) => AppTransitions.tab(
              state,
              HomeScreen(
                showWelcome: state.uri.queryParameters['welcome'] == '1',
                showTour: state.uri.queryParameters['tour'] == '1',
              ),
            ),
          ),
          GoRoute(
            path: '/calculator',
            pageBuilder: (context, state) =>
                AppTransitions.tab(state, const BmiCalculatorScreen()),
          ),
          GoRoute(
            path: '/history',
            pageBuilder: (context, state) =>
                AppTransitions.tab(state, const BmiHistoryScreen()),
          ),
          GoRoute(
            path: '/progress',
            pageBuilder: (context, state) => AppTransitions.tab(
              state,
              const TargetBmiScreen(showProgress: true),
            ),
          ),
          GoRoute(
            path: '/target',
            pageBuilder: (context, state) =>
                AppTransitions.tab(state, const TargetBmiScreen()),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (context, state) =>
                AppTransitions.tab(state, const ProfileScreen()),
            routes: [
              GoRoute(
                path: 'edit',
                pageBuilder: (context, state) =>
                    AppTransitions.slide(state, const EditProfileScreen()),
              ),
              GoRoute(
                path: 'feedback',
                pageBuilder: (context, state) =>
                    AppTransitions.slide(state, const FeedbackScreen()),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/reminders',
        pageBuilder: (context, state) =>
            AppTransitions.slide(state, const BmiReminderScreen()),
      ),
      // Halaman detail berdiri sendiri, tanpa logo header dan navbar utama.
      GoRoute(
        path: '/notifications',
        pageBuilder: (context, state) =>
            AppTransitions.slide(state, const NotificationsScreen()),
      ),
      GoRoute(
        path: '/articles',
        pageBuilder: (context, state) =>
            AppTransitions.slide(state, const ArticleScreen()),
        routes: [
          GoRoute(
            path: ':articleId',
            pageBuilder: (context, state) {
              final id = state.pathParameters['articleId']!;
              final article = state.extra is ArticleItem ? state.extra as ArticleItem : null;
              return AppTransitions.slide(
                state,
                ArticleDetailScreen(articleId: id, initialArticle: article),
              );
            },
          ),
        ],
      ),
      // Halaman rekomendasi adalah detail full-screen, tanpa header dan
      // bottom navigation milik ShellScreen (sesuai tiga desain UI).
      GoRoute(
        path: '/recommendations',
        pageBuilder: (context, state) => AppTransitions.slide(
          state,
          LifestyleRecommendationsScreen(
            initialTab: int.tryParse(state.uri.queryParameters['tab'] ?? '') ?? 0,
          ),
        ),
      ),
      GoRoute(
        path: '/result',
        pageBuilder: (context, state) {
          final result = state.extra is BmiResult ? state.extra as BmiResult : null;
          return AppTransitions.slide(state, ResultScreen(result: result));
        },
      ),
      GoRoute(
        path: '/admin',
        pageBuilder: (context, state) =>
            AppTransitions.fade(state, const AdminScreen()),
      ),
    ],
  );

  String? _redirect(BuildContext context, GoRouterState state) {
    final auth = authBloc.state;
    final location = state.uri.path;
    final isPublic = location == '/login' || location == '/register';
    // Beranda boleh dilihat tanpa akun. Semua fitur lainnya wajib login.
    // URL yang diminta disimpan untuk dibuka setelah berhasil masuk.
    final isPreview = location == '/home';

    // Beranda preview tetap dapat dibuka ketika sesi lama sedang diperiksa.
    if (auth.status == AuthStatus.initial || auth.status == AuthStatus.loading) {
      return (isPublic || isPreview)
          ? null
          : '/login?redirect=${Uri.encodeComponent(state.uri.toString())}';
    }

    // Pengunjung bisa melihat Beranda, tetapi harus login sebelum memakai fitur.
    if (!auth.isAuthenticated && !auth.isAdmin) {
      if (isPublic || isPreview) return null;
      return '/login?redirect=${Uri.encodeComponent(state.uri.toString())}';
    }

    // Login manual tetap ditangani listener LoginScreen agar tujuan awal
    // tidak hilang. Sesi pulih memakai initialLocation Beranda/Admin.
    if (isPublic) return null;
    if (isPreview && (state.uri.queryParameters.containsKey('welcome') ||
        state.uri.queryParameters.containsKey('tour'))) {
      return auth.isAdmin ? '/admin' : '/home';
    }

    if (auth.isAdmin) {
      return location == '/admin' ? null : '/admin';
    }
    if (location == '/admin') return '/home';
    return null;
  }
}
