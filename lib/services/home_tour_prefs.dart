import 'package:shared_preferences/shared_preferences.dart';

/// Menyimpan permintaan panduan dan status selesai per akun.
/// Panduan hanya dibuka sesudah pengguna menekan Mulai Menjelajah
/// dan memiliki sesi login yang valid.
class HomeTourPrefs {
  HomeTourPrefs._();

  static const _pendingKey = 'cekbmiku_tour_requested_after_explore_v1';
  static const _completedPrefix = 'cekbmiku_tour_completed_logged_in_v1_';

  static String _completedKey(String email) =>
      '$_completedPrefix${email.trim().toLowerCase()}';

  static Future<void> requestAfterExplore() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_pendingKey, true);
  }

  static Future<bool> isCompletedFor(String email) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_completedKey(email)) ?? false;
  }

  static Future<bool> shouldStartAfterLogin(String email) async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getBool(_pendingKey) ?? false) &&
        !(prefs.getBool(_completedKey(email)) ?? false);
  }

  static Future<void> finishFor(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_completedKey(email), true);
    await prefs.remove(_pendingKey);
  }

  static Future<void> clearRequest() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_pendingKey);
  }
}
