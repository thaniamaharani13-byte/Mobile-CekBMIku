import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/auth/auth_bloc.dart';
import '../../services/bmi_reminder_service.dart';
import '../../services/notification_store.dart';
import '../../services/push_service.dart';

part 'notification_state.dart';

/// Notifikasi pengguna yang sedang login.
///
/// - Diambil dari database setiap kali pengguna masuk, saat aplikasi dibuka
///   kembali, dan otomatis tiap [pollInterval] selama aplikasi terbuka.
/// - Pengguna baru mulai dari daftar kosong, dan daftar dikosongkan saat keluar akun.
/// - Notifikasi baru (mis. admin menerbitkan artikel) memunculkan notifikasi
///   sistem bila izin sudah diberikan. Saat aplikasi di latar belakang atau
///   tertutup, push dikirim server lewat Firebase (lihat [PushService]).
class NotificationCubit extends Cubit<NotificationState> {
  NotificationCubit(this._auth, {this.onNewNotices})
      : super(const NotificationState()) {
    _authSub = _auth.stream.listen(_onAuth);
    _onAuth(_auth.state);
  }

  static const pollInterval = Duration(seconds: 60);

  final AuthBloc _auth;

  /// Dipanggil saat ada notifikasi baru, mis. untuk menyegarkan daftar artikel.
  final VoidCallback? onNewNotices;

  StreamSubscription<AuthState>? _authSub;
  Timer? _timer;
  NotificationStore? _store;
  String? _email;
  bool _primed = false;
  bool _refreshing = false;
  final Set<String> _seen = <String>{};

  void _onAuth(AuthState auth) {
    if (auth.status == AuthStatus.loading || auth.status == AuthStatus.failure ||
        auth.status == AuthStatus.initial) return;
    final email = auth.isAuthenticated ? auth.user?.email : null;
    if (email == _email) return;
    _email = email;
    _timer?.cancel();
    _timer = null;
    _seen.clear();
    _primed = false;

    if (email == null) {
      _store = null;
      emit(const NotificationState());
      return;
    }
    _store = NotificationStore(email);
    emit(const NotificationState(status: NotificationStatus.loading));
    unawaited(refresh());
    // Bila push aktif, kabar baru datang lewat push; polling hanya menyegarkan
    // daftar (tanpa notifikasi lokal) agar tidak muncul ganda.
    _timer = Timer.periodic(
      pollInterval,
      (_) => unawaited(refresh(announce: !PushService.instance.active)),
    );
  }

  /// Ambil daftar terbaru dari database. [announce] = false menyegarkan daftar
  /// tanpa memunculkan notifikasi sistem (dipakai saat push Firebase aktif).
  Future<void> refresh({bool announce = true}) async {
    final store = _store;
    if (store == null || _refreshing) return;
    _refreshing = true;
    try {
      final items = await store.fetch();
      if (isClosed || store != _store) return;
      if (items == null) {
        if (state.status != NotificationStatus.loaded) {
          emit(state.copyWith(status: NotificationStatus.failure));
        }
        return;
      }

      final fresh = items
          .where((n) => n.unread && !_seen.contains(n.id))
          .toList();
      _seen.addAll(items.map((n) => n.id));
      emit(NotificationState(status: NotificationStatus.loaded, items: items));

      // Muat pertama setelah login hanya mengisi daftar. Notifikasi sistem dan
      // penyegaran artikel hanya untuk yang datang sesudahnya.
      if (_primed && fresh.isNotEmpty) {
        onNewNotices?.call();
        for (final notice in announce ? fresh.take(3) : const <AppNotice>[]) {
          unawaited(BmiReminderService.instance.showNow(
            id: notice.id.hashCode & 0x3fffffff,
            title: notice.title,
            body: notice.message,
          ));
        }
      }
      _primed = true;
    } catch (error) {
      debugPrint('CEKBMI NOTICES: refresh gagal ($error)');
    } finally {
      _refreshing = false;
    }
  }

  Future<void> markRead(String id) async {
    final target = state.items.where((n) => n.id == id).toList();
    if (target.isEmpty || !target.first.unread) return;
    emit(state.copyWith(
      items: [for (final n in state.items) n.id == id ? n.copyWith(unread: false) : n],
    ));
    try {
      await _store?.markRead(id);
    } catch (_) {
      // Tampilan sudah diperbarui; status sebenarnya dicocokkan pada penyegaran berikut.
    }
  }

  Future<void> remove(String id) async {
    emit(state.copyWith(items: state.items.where((n) => n.id != id).toList()));
    try {
      await _store?.remove(id);
    } catch (_) {
      unawaited(refresh());
    }
  }

  Future<void> clear() async {
    emit(state.copyWith(items: const <AppNotice>[]));
    try {
      await _store?.clear();
    } catch (_) {
      unawaited(refresh());
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    _authSub?.cancel();
    return super.close();
  }
}
