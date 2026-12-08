import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import 'api_config.dart';
import 'api_store.dart';
import 'goal_store.dart';
import 'local_store.dart';

export '../models/models.dart' show AppNotice;

/// Notifikasi milik satu akun.
///
/// Mode server (ApiConfig.enabled = true): diambil dari tabel notifications di
/// database. Akun baru otomatis kosong, dan pemberitahuan artikel baru muncul
/// setelah admin mempublikasikan artikel.
///
/// Mode lokal (ApiConfig.enabled = false): perilaku lama, contoh notifikasi
/// disimpan di perangkat.
class NotificationStore {
  NotificationStore(this.email);

  final String email;
  final ApiStore _api = ApiStore();

  String get _key => 'notifications_v1_${Uri.encodeComponent(email.toLowerCase())}';

  /// Ambil daftar notifikasi. null = server tidak terjangkau (daftar lama dibiarkan).
  Future<List<AppNotice>?> fetch() async {
    if (ApiConfig.enabled) return _api.getNotices();
    return load();
  }

  Future<void> markRead(String id) async {
    if (ApiConfig.enabled) return _api.markNoticeRead(id);
    final items = await load();
    await save(items.map((n) => n.id == id ? n.copyWith(unread: false) : n).toList());
  }

  Future<void> remove(String id) async {
    if (ApiConfig.enabled) return _api.deleteNotice(id);
    final items = await load();
    await save(items.where((n) => n.id != id).toList());
  }

  Future<void> clear() async {
    if (ApiConfig.enabled) return _api.clearNotices();
    await save(<AppNotice>[]);
  }

  // ------------------------------------------------------------ mode lokal

  Future<List<AppNotice>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      try {
        return (jsonDecode(raw) as List)
            .map((e) => AppNotice.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      } catch (_) {
        return [];
      }
    }
    // Contoh notifikasi dibuat sekali, memakai data BMI dan target yang ada.
    final history = await LocalStore().historyFor(email);
    final goal = await GoalStore().getGoal(email);
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    final last = history.isEmpty ? null : ([...history]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt))).first;
    final notices = <AppNotice>[
      AppNotice(
        id: 'weekly', title: 'Waktunya cek BMI mingguan',
        message: 'Yuk, ukur berat badan dan cek BMI untuk memantau perkembanganmu.',
        createdAt: DateTime(now.year, now.month, now.day, 8),
        icon: 'bell', unread: true,
      ),
      AppNotice(
        id: 'motivation', title: 'Tetap semangat menuju target!',
        message: goal == null
            ? 'Tetapkan target BMI-mu dan lanjutkan kebiasaan sehat, ya.'
            : 'Target BMI ${goal.toStringAsFixed(1).replaceAll('.', ',')} sudah tersimpan. Lanjutkan kebiasaan sehatmu, ya.',
        createdAt: DateTime(now.year, now.month, now.day, 7, 30),
        icon: 'target', unread: true,
      ),
      AppNotice(
        id: 'history',
        title: last == null ? 'Mulai catat hasil BMI-mu' : 'Hasil pemeriksaan tersimpan',
        message: last == null
            ? 'Cek BMI pertamamu untuk mulai melihat riwayat perkembangan.'
            : 'BMI terakhir ${last.bmi.toStringAsFixed(1).replaceAll('.', ',')}, kategori ${last.category}. Lihat detailnya di Riwayat.',
        createdAt: DateTime(yesterday.year, yesterday.month, yesterday.day, 9, 15),
        icon: 'bmi',
      ),
      AppNotice(
        id: 'movement', title: 'Saatnya bergerak sejenak',
        message: 'Luangkan 30 menit untuk berjalan kaki. Langkah kecil, manfaat besar!',
        createdAt: DateTime(yesterday.year, yesterday.month, yesterday.day, 7),
        icon: 'heart',
      ),
    ];
    await save(notices);
    return notices;
  }

  Future<void> save(List<AppNotice> notices) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(notices.map((n) => n.toJson()).toList()));
  }
}
