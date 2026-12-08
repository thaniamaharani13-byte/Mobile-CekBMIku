/// Pengaturan koneksi ke backend Laravel (CekBMIKu API).
class ApiConfig {
  const ApiConfig._();

  /// true  = data diambil dari server Laravel.
  /// false = mode lokal seperti sebelumnya (SharedPreferences), tanpa server.
  static const bool enabled = true;

  /// Alamat API. 10.0.2.2 adalah alamat laptop dilihat dari Android Emulator.
  /// Untuk HP fisik, jalankan dengan IP laptop di Wi-Fi yang sama, misalnya:
  /// flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000/api/v1
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://172.20.10.3:8000/api/v1',
  );
}
