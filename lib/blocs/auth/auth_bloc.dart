import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/models.dart';
import '../../services/local_store.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._store) : super(const AuthState()) {
    on<AuthAppStarted>(_onStarted);
    on<AuthLoginSubmitted>(_onLogin);
    on<AuthLogoutRequested>(_onLogout);
    on<AuthUserUpdated>(_onUserUpdated);
  }

  final LocalStore _store;

  Future<void> _onStarted(
    AuthAppStarted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState(status: AuthStatus.loading));
    try {
      await _store.restoreSession();
      if (await _store.hasRememberedAdmin()) {
        await _store.completeOnboarding();
        emit(const AuthState(status: AuthStatus.adminAuthenticated));
        return;
      }
      final user = await _store.currentUser();
      if (user != null) {
        await _store.completeOnboarding();
        emit(AuthState(status: AuthStatus.authenticated, user: user));
        return;
      }
      emit(const AuthState(status: AuthStatus.guest));
    } catch (_) {
      // Token yang masih tersimpan tidak dihapus ketika jaringan bermasalah.
      emit(const AuthState(
        status: AuthStatus.failure,
        message: 'Sesi belum dapat diperiksa. Periksa koneksi server lalu coba lagi.',
      ));
    }
  }

  Future<void> _onLogin(
    AuthLoginSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    final identity = event.identity.trim();
    if (identity.isEmpty || event.password.isEmpty) {
      emit(const AuthState(
        status: AuthStatus.failure,
        message: 'Email/username dan password wajib diisi.',
      ));
      return;
    }

    emit(const AuthState(status: AuthStatus.loading));

    try {
      if (await _store.loginAdmin(
        identity,
        event.password,
        rememberMe: event.rememberMe,
      )) {
        emit(const AuthState(status: AuthStatus.adminAuthenticated));
        return;
      }

      final user = await _store.loginUser(
        identity,
        event.password,
        rememberMe: event.rememberMe,
      );
      if (user == null) {
        emit(AuthState(
          status: AuthStatus.failure,
          message: _store.lastLoginError ?? 'Email/username atau password salah.',
        ));
        return;
      }

      emit(AuthState(status: AuthStatus.authenticated, user: user));
    } catch (_) {
      emit(const AuthState(
        status: AuthStatus.failure,
        message: 'Sesi login tidak dapat disimpan. Silakan coba lagi.',
      ));
    }
  }

  Future<void> _onLogout(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      await _store.logout();
      emit(const AuthState(status: AuthStatus.guest));
    } catch (_) {
      emit(AuthState(
        status: state.status,
        user: state.user,
        message: 'Sesi belum dapat dihapus. Silakan coba keluar lagi.',
      ));
    }
  }

  void _onUserUpdated(
    AuthUserUpdated event,
    Emitter<AuthState> emit,
  ) {
    emit(AuthState(status: AuthStatus.authenticated, user: event.user));
  }
}
