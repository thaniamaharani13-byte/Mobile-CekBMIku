import 'package:cekbmiku/blocs/auth/auth_bloc.dart';
import 'package:cekbmiku/models/models.dart';
import 'package:cekbmiku/services/local_store.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeStore extends LocalStore {
  _FakeStore({this.user, this.admin = false, this.offline = false});
  AppUser? user;
  bool admin;
  bool offline;
  bool onboardingCompleted = false;

  @override
  Future<void> restoreSession() async {
    if (offline) throw StateError('Server unavailable');
  }

  @override
  Future<AppUser?> currentUser() async => user;

  @override
  Future<bool> hasRememberedAdmin() async => admin;

  @override
  Future<void> completeOnboarding() async {
    onboardingCompleted = true;
  }

  @override
  Future<void> logout() async {
    user = null;
    admin = false;
  }
}

Future<AuthState> _start(AuthBloc bloc) {
  final result = bloc.stream.firstWhere(
    (s) => s.status != AuthStatus.initial && s.status != AuthStatus.loading,
  );
  bloc.add(const AuthAppStarted());
  return result;
}

void main() {
  const user = AppUser(name: 'Test', email: 'test@example.com', password: '', age: 20, gender: 'L');

  test('restored user is authenticated, and onboarding is completed', () async {
    final store = _FakeStore(user: user);
    final bloc = AuthBloc(store);
    addTearDown(bloc.close);
    final state = await _start(bloc);
    expect(state.isAuthenticated, isTrue);
    expect(state.user, user);
    expect(store.onboardingCompleted, isTrue);
  });

  test('restored admin retains admin route eligibility', () async {
    final store = _FakeStore(admin: true);
    final bloc = AuthBloc(store);
    addTearDown(bloc.close);
    expect((await _start(bloc)).isAdmin, isTrue);
    expect(store.onboardingCompleted, isTrue);
  });

  test('no token or session stays guest', () async {
    final store = _FakeStore();
    final bloc = AuthBloc(store);
    addTearDown(bloc.close);
    expect((await _start(bloc)).status, AuthStatus.guest);
    expect(store.onboardingCompleted, isFalse);
  });

  test('server failure allows retry instead of forcing guest', () async {
    final store = _FakeStore(user: user, offline: true);
    final bloc = AuthBloc(store);
    addTearDown(bloc.close);
    expect((await _start(bloc)).status, AuthStatus.failure);
    store.offline = false;
    expect((await _start(bloc)).isAuthenticated, isTrue);
  });

  test('explicit logout removes session and next startup is guest', () async {
    final store = _FakeStore(user: user);
    final bloc = AuthBloc(store);
    addTearDown(bloc.close);
    await _start(bloc);
    final logout = bloc.stream.firstWhere((s) => s.status == AuthStatus.guest);
    bloc.add(const AuthLogoutRequested());
    await logout;
    expect(store.user, isNull);
    expect((await _start(bloc)).status, AuthStatus.guest);
  });
}
