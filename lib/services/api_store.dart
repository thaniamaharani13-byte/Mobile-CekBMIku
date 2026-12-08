import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import 'api_client.dart';
import 'api_config.dart';
import 'media_url.dart';
import 'push_service.dart';

/// Sesi login ke server (token ada di ApiClient, data pengguna ada di sini).
class ApiSession {
  ApiSession._();

  static AppUser? user;
  static bool isAdminRole = false;

  static bool get isLoggedIn => ApiClient.instance.token != null;
  static bool get isAdmin => isLoggedIn && isAdminRole;
  static bool get isUser => isLoggedIn && !isAdminRole;

  static void clear() {
    ApiClient.instance.token = null;
    user = null;
    isAdminRole = false;
  }
}

/// Versi server dari fungsi-fungsi LocalStore. Nama dan bentuk hasilnya dibuat
/// sama agar BLoC, Cubit, dan layar tidak perlu diubah.
class ApiStore {
  // Token disimpan per alamat server, bukan password pengguna.
  static const _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
  static String get _sessionKey => 'sanctum_session:${ApiConfig.baseUrl}';

  /// Memulihkan token dan meminta profil terkini. Gangguan jaringan/server
  /// tidak menghapus token; hanya respons 401 yang mengakhiri sesi.
  Future<void> restoreSession() async {
    ApiSession.clear();
    final token = await _secureStorage.read(key: _sessionKey);
    if (token == null || token.isEmpty) return;
    ApiClient.instance.token = token;
    try {
      final res = await ApiClient.instance.get('/auth/me');
      if (res is! Map || res['user'] is! Map) {
        throw StateError('Respons profil server tidak valid.');
      }
      final data = _map(res['user']);
      final user = await _restoreBirthDate(_toUser(data));
      ApiSession.user = user;
      ApiSession.isAdminRole = data['role'] == 'admin';
    } on ApiException catch (e) {
      ApiSession.clear();
      if (e.isUnauthorized) {
        await _secureStorage.delete(key: _sessionKey);
        return;
      }
      rethrow;
    } catch (_) {
      ApiSession.clear();
      rethrow;
    }
  }

  /// Pesan khusus bila login gagal karena server/jaringan (bukan salah password).
  String? lastLoginError;

  /// Gambar bawaan aplikasi per kategori, dipakai bila artikel dari server
  /// tidak memakai gambar bawaan aplikasi (tampilan tetap sama seperti sebelumnya).
  static const Map<String, String> _categoryImages = {
    'Kurus': 'assets/images/articles/kurus1.jpg',
    'Normal': 'assets/images/articles/normal1.jpg',
    'Kelebihan Berat Badan': 'assets/images/articles/kelebihan1.png',
    'Obesitas': 'assets/images/articles/obesitas1.jpg',
  };

  // ---------------------------------------------------------------- mapping

  static List<dynamic> _list(dynamic res) {
    if (res is Map && res['data'] is List) {
      return List<dynamic>.from(res['data'] as List);
    }
    return const <dynamic>[];
  }

  static Map<String, dynamic> _map(dynamic value) =>
      Map<String, dynamic>.from(value as Map);

  static DateTime _time(dynamic value) =>
      (DateTime.tryParse('${value ?? ''}') ?? DateTime.now()).toLocal();

  static String? _nullIfEmpty(dynamic value) {
    final text = '${value ?? ''}'.trim();
    return text.isEmpty ? null : text;
  }

  static AppUser _toUser(Map<String, dynamic> j) => AppUser(
        name: (j['name'] as String?) ?? '',
        email: (j['email'] as String?) ?? '',
        password: '', // password tidak pernah dikirim server
        age: (j['age'] as num?)?.toInt() ?? 0,
        gender: (j['gender'] as String?) ?? '',
        birthDate: AppUser.parseBirthDate(j['birth_date'] ?? j['birthDate']),
      );

  // Kompatibilitas backend lama: simpan tanggal lahir per server dan akun
  // jika API belum menyediakan kolom birth_date. Tidak memakai umur lama
  // untuk menebak tanggal lahir pengguna.
  static String _birthDateKey(String email) =>
      'profile_birth_date:${ApiConfig.baseUrl}:${email.trim().toLowerCase()}';

  Future<AppUser> _restoreBirthDate(AppUser user) async {
    if (user.birthDate != null) return user;
    try {
      final prefs = await SharedPreferences.getInstance();
      final date = AppUser.parseBirthDate(prefs.getString(_birthDateKey(user.email)));
      return date == null ? user : user.copyWith(birthDate: date);
    } catch (e) {
      debugPrint('CEKBMI API: tanggal lahir lokal tidak dapat dibaca: $e');
      return user;
    }
  }

  Future<void> _saveBirthDate(AppUser user) async {
    final date = user.birthDate;
    if (date == null) return;
    final prefs = await SharedPreferences.getInstance();
    final saved = await prefs.setString(
      _birthDateKey(user.email), AppUser.formatBirthDate(date),
    );
    if (!saved) throw StateError('Tanggal lahir tidak dapat disimpan di perangkat.');
  }

  static BmiResult _toBmi(Map<String, dynamic> j) => BmiResult(
        id: '${j['id']}',
        userEmail: (j['userEmail'] as String?) ?? '',
        heightCm: (j['heightCm'] as num).toDouble(),
        weightKg: (j['weightKg'] as num).toDouble(),
        bmi: (j['bmi'] as num).toDouble(),
        idealWeight: (j['idealWeight'] as num?)?.toDouble() ?? 0.0,
        category: (j['category'] as String?) ?? '',
        gender: (j['gender'] as String?) ?? 'L',
        createdAt: _time(j['createdAt']),
      );

  static ArticleItem _toArticle(Map<String, dynamic> j) {
    final category = (j['category'] as String?) ?? '';
    final image = (j['image'] as String?) ?? '';
    return ArticleItem(
      id: '${j['id']}',
      title: (j['title'] as String?) ?? '',
      description: (j['description'] as String?) ?? '',
      // Gambar bawaan sesuai kategori, dipakai hanya bila admin tidak
      // mengunggah gambar (atau gambarnya gagal dimuat).
      image: image.startsWith('assets/')
          ? image
          : (_categoryImages[category] ?? _categoryImages['Normal']!),
      category: category,
      sourceUrl: _nullIfEmpty(j['sourceUrl']),
      imageUrl: MediaUrl.resolve(image),
      publishedAt: DateTime.tryParse('${j['publishedAt'] ?? ''}')?.toLocal(),
      topicCategory: _nullIfEmpty(j['topicCategory']),
    );
  }

  static AppNotice _toNotice(Map<String, dynamic> j) => AppNotice(
        id: '${j['id']}',
        title: (j['title'] as String?) ?? '',
        message: (j['message'] as String?) ?? '',
        createdAt: _time(j['createdAt']),
        icon: (j['icon'] as String?) ?? 'bell',
        unread: j['unread'] == true,
        type: _nullIfEmpty(j['type']),
        articleId: _nullIfEmpty(j['articleId']),
      );

  static FeedbackItem _toFeedback(Map<String, dynamic> j) => FeedbackItem(
        id: '${j['id']}',
        userEmail: (j['userEmail'] as String?) ?? '',
        userName: (j['userName'] as String?) ?? '',
        message: (j['message'] as String?) ?? '',
        createdAt: _time(j['createdAt']),
      );

  // ------------------------------------------------------------------- auth

  Future<String?> register(AppUser user) async {
    try {
      final res = await ApiClient.instance.post('/auth/register', {
        'name': user.name,
        'email': user.email,
        'password': user.password,
        if (user.age > 0) 'age': user.age,
        if (user.gender == 'L' || user.gender == 'P') 'gender': user.gender,
      });

      // Aplikasi meminta pengguna masuk setelah mendaftar, jadi token yang
      // dibuat saat register langsung dicabut.
      final issued = res is Map ? res['token'] : null;
      if (issued is String) {
        final previous = ApiClient.instance.token;
        ApiClient.instance.token = issued;
        try {
          await ApiClient.instance.post('/auth/logout');
        } catch (_) {}
        ApiClient.instance.token = previous;
      }
      return null;
    } on ApiException catch (e) {
      final emailErrors = e.errors['email'];
      if (emailErrors is List && emailErrors.isNotEmpty) {
        final first = '${emailErrors.first}';
        if (first.toLowerCase().contains('taken')) {
          return 'Email sudah terdaftar. Silakan login.';
        }
        return first;
      }
      final passwordErrors = e.errors['password'];
      if (passwordErrors is List && passwordErrors.isNotEmpty) {
        return '${passwordErrors.first}';
      }
      return e.message;
    }
  }

  // AuthBloc memanggil loginAdmin() lalu loginUser() dengan kredensial yang
  // sama. Server cukup dihubungi sekali; hasilnya dipakai bersama.
  String? _attemptKey;
  Map<String, dynamic>? _attemptData;
  ApiException? _attemptError;

  Future<void> _attempt(String identity, String password) async {
    final key = '${identity.trim().toLowerCase()}\n$password';
    if (_attemptKey == key) return;
    _attemptKey = key;
    _attemptData = null;
    _attemptError = null;
    try {
      final res = await ApiClient.instance.post('/auth/login', {
        'email': identity.trim(),
        'password': password,
      });
      if (res is Map) _attemptData = _map(res);
    } on ApiException catch (e) {
      _attemptError = e;
    }
  }

  Future<void> _activate(Map<String, dynamic> data) async {
    final user = _map(data['user']);
    final token = data['token'];
    if (token is! String || token.isEmpty) {
      throw StateError('Token login tidak tersedia.');
    }
    final isAdmin = user['role'] == 'admin';
    final mapped = _toUser(user);
    final profile = isAdmin ? mapped : await _restoreBirthDate(mapped);
    await _secureStorage.write(key: _sessionKey, value: token);
    ApiClient.instance.token = token;
    ApiSession.isAdminRole = isAdmin;
    ApiSession.user = profile;
  }

  Future<bool> loginAdmin(String identity, String password) async {
    await _attempt(identity, password);
    final data = _attemptData;
    if (data == null || data['user'] is! Map) return false;
    if (_map(data['user'])['role'] != 'admin') return false;
    _attemptKey = null;
    _attemptData = null;
    _attemptError = null;
    await _activate(data);
    return true;
  }

  Future<AppUser?> loginUser(String identity, String password) async {
    await _attempt(identity, password);
    final data = _attemptData;
    final error = _attemptError;
    _attemptKey = null;
    _attemptData = null;
    _attemptError = null;

    if (data == null || data['user'] is! Map) {
      final serverProblem = error != null &&
          (error.isNetwork || error.statusCode == 429 || error.statusCode >= 500);
      lastLoginError = serverProblem ? error.message : null;
      return null;
    }
    lastLoginError = null;
    await _activate(data);
    return ApiSession.user;
  }

  Future<void> logout() async {
    // Hapus token persisten terlebih dahulu agar logout tetap berlaku
    // walaupun server sedang tidak dapat dihubungi.
    await _secureStorage.delete(key: _sessionKey);
    try {
      if (ApiSession.isLoggedIn) {
        await PushService.instance.setLoggedIn(false);
        await ApiClient.instance.post('/auth/logout');
      }
    } catch (_) {}
    ApiSession.clear();
  }

  // ------------------------------------------------------------------ profil

  Future<List<AppUser>> getUsers() async {
    try {
      if (ApiSession.isAdmin) {
        final res = await ApiClient.instance.get('/admin/users');
        return _list(res).map((e) => _toUser(_map(e))).toList();
      }
      if (ApiSession.isUser) {
        final res = await ApiClient.instance.get('/auth/me');
        if (res is Map && res['user'] is Map) {
          ApiSession.user = await _restoreBirthDate(_toUser(_map(res['user'])));
        }
        final current = ApiSession.user;
        return current == null ? <AppUser>[] : <AppUser>[current];
      }
    } catch (_) {
      final current = ApiSession.user;
      if (ApiSession.isUser && current != null) return <AppUser>[current];
    }
    return <AppUser>[];
  }

  Future<void> updateUser(AppUser updated) async {
    if (!ApiSession.isUser) {
      throw StateError('Sesi berakhir. Silakan login kembali.');
    }
    final res = await ApiClient.instance.put('/profile', {
      'name': updated.name,
      // Pertahankan kontrak API lama yang masih menerima age.
      'age': updated.age,
      'gender': updated.gender,
      if (updated.birthDate != null)
        'birth_date': AppUser.formatBirthDate(updated.birthDate!),
    });
    final returned = res is Map && res['user'] is Map
        ? _toUser(_map(res['user']))
        : updated;
    // Server lama bisa mengabaikan birth_date. Simpan tanggal yang dipilih
    // setelah PUT berhasil agar login berikutnya tetap memuatnya.
    await _saveBirthDate(updated);
    ApiSession.user = updated.birthDate == null
        ? returned
        : returned.copyWith(birthDate: updated.birthDate);
  }

  Future<void> deleteUser(String email) async {
    if (!ApiSession.isAdmin) return;
    final res = await ApiClient.instance.get('/admin/users');
    for (final item in _list(res)) {
      final row = _map(item);
      final rowEmail = ((row['email'] as String?) ?? '').toLowerCase();
      if (rowEmail == email.toLowerCase()) {
        await ApiClient.instance.delete('/admin/users/${row['id']}');
        break;
      }
    }
  }

  // ------------------------------------------------------------------ riwayat

  Future<List<BmiResult>> getHistory() async {
    try {
      final path = ApiSession.isAdmin
          ? '/admin/bmi'
          : (ApiSession.isUser ? '/bmi' : null);
      if (path == null) return <BmiResult>[];
      final res = await ApiClient.instance.get(path);
      final items = _list(res).map((e) => _toBmi(_map(e))).toList();
      items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return items;
    } catch (_) {
      return <BmiResult>[];
    }
  }

  Future<List<BmiResult>> historyFor(String email) async {
    if (!ApiSession.isUser) return <BmiResult>[];
    return getHistory();
  }

  Future<void> addBmi(BmiResult result) async {
    if (!ApiSession.isUser) return;
    try {
      await ApiClient.instance.post('/bmi', {
        'heightCm': result.heightCm,
        'weightKg': result.weightKg,
        'gender': result.gender,
      });
    } catch (e) {
      // Hasil tetap tampil di layar walau server tidak terjangkau.
      debugPrint('CEKBMI API: riwayat BMI gagal disimpan ke server: $e');
    }
  }

  // ----------------------------------------------------------------- feedback

  Future<List<FeedbackItem>> getFeedback() async {
    if (!ApiSession.isAdmin) return <FeedbackItem>[];
    try {
      final res = await ApiClient.instance.get('/admin/feedback');
      return _list(res).map((e) => _toFeedback(_map(e))).toList();
    } catch (_) {
      return <FeedbackItem>[];
    }
  }

  Future<void> addFeedback(FeedbackItem item) async {
    if (!ApiSession.isUser) return;
    await ApiClient.instance.post('/feedback', {'message': item.message});
  }

  // -------------------------------------------------------------------- konten

  /// null = server tidak terjangkau, pemanggil memakai data lokal.
  Future<List<ArticleItem>?> getArticles() async {
    try {
      final res = await ApiClient.instance
          .get(ApiSession.isAdmin ? '/admin/articles' : '/articles');
      return _list(res).map((e) => _toArticle(_map(e))).toList();
    } catch (_) {
      return null;
    }
  }

  Future<List<FaqItem>?> getFaqs() async {
    try {
      final res = await ApiClient.instance.get('/faqs');
      return _list(res).map((e) {
        final j = _map(e);
        return FaqItem(
          id: '${j['id']}',
          question: (j['question'] as String?) ?? '',
          answer: (j['answer'] as String?) ?? '',
        );
      }).toList();
    } catch (_) {
      return null;
    }
  }

  Future<AboutContent?> getAbout() async {
    try {
      final res = await ApiClient.instance.get('/about');
      final data = res is Map ? res['data'] : null;
      if (data is! Map) return null;
      final j = _map(data);
      final image = (j['image'] as String?) ?? '';
      return AboutContent(
        title: (j['title'] as String?) ?? 'Tentang CekBMIKu',
        opening: (j['opening'] as String?) ?? '',
        goal: (j['goal'] as String?) ?? '',
        features: (j['features'] as String?) ?? '',
        email: (j['email'] as String?) ?? 'cekbmiku@gmail.com',
        image: image.isEmpty ? 'assets/images/banner_tentang_kami.jpg' : image,
      );
    } catch (_) {
      return null;
    }
  }

  // ----------------------------------------------------------------- favorit

  Future<Set<String>?> getFavoriteIds() async {
    if (!ApiSession.isUser) return null;
    try {
      final res = await ApiClient.instance.get('/favorites');
      return _list(res).map((e) => '$e').toSet();
    } catch (_) {
      return null;
    }
  }

  /// true bila berhasil disimpan di server.
  Future<bool> saveFavoriteIds(Set<String> ids) async {
    if (!ApiSession.isUser) return false;
    try {
      final current = await getFavoriteIds() ?? <String>{};
      for (final id in ids.difference(current)) {
        await ApiClient.instance.put('/favorites/$id', {'favorite': true});
      }
      for (final id in current.difference(ids)) {
        await ApiClient.instance.put('/favorites/$id', {'favorite': false});
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  // -------------------------------------------------------------- notifikasi

  /// null = server tidak terjangkau (daftar lama sebaiknya dibiarkan).
  Future<List<AppNotice>?> getNotices() async {
    if (!ApiSession.isUser) return <AppNotice>[];
    try {
      final res = await ApiClient.instance.get('/notifications');
      return _list(res).map((e) => _toNotice(_map(e))).toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> markNoticeRead(String id) async {
    if (!ApiSession.isUser) return;
    await ApiClient.instance.patch('/notifications/$id/read');
  }

  Future<void> deleteNotice(String id) async {
    if (!ApiSession.isUser) return;
    await ApiClient.instance.delete('/notifications/$id');
  }

  Future<void> clearNotices() async {
    if (!ApiSession.isUser) return;
    await ApiClient.instance.delete('/notifications');
  }

}
