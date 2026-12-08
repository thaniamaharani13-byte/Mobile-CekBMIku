import 'api_config.dart';

/// Menyusun alamat gambar dari path di database.
///
/// Database hanya menyimpan path relatif (mis. articles/abc.jpg atau
/// profile-photos/xyz.jpg). Alamat lengkapnya disusun dari alamat API yang
/// sedang dipakai aplikasi, sehingga tetap benar di emulator, HP lewat IP
/// laptop, maupun lewat adb reverse (localhost).
class MediaUrl {
  const MediaUrl._();

  /// Contoh: http://192.168.1.10:8000
  static String get origin {
    final uri = Uri.parse(ApiConfig.baseUrl);
    final port = uri.hasPort ? ':${uri.port}' : '';
    return '${uri.scheme}://${uri.host}$port';
  }

  /// null bila path kosong atau merupakan asset bawaan aplikasi.
  static String? resolve(String? path) {
    var value = (path ?? '').trim();
    if (value.isEmpty || value.startsWith('assets/')) return null;
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }
    value = value.replaceFirst(RegExp(r'^/+'), '');
    if (value.startsWith('storage/')) value = value.substring('storage/'.length);
    return '$origin/storage/$value';
  }
}
