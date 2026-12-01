# Finalisasi Transisi Halaman

Hanya GERAKAN perpindahan halaman yang diubah. Isi, warna, ukuran, dan susunan
setiap layar tidak disentuh.

## Berkas

| Berkas | Perubahan |
|---|---|
| `lib/router/app_transitions.dart` | **Baru.** Satu tempat untuk semua transisi: `slide`, `fade`, `tab`, dan `waitForRouteTransition()`. |
| `lib/router/app_router.dart` | Semua `builder:` menjadi `pageBuilder:` yang memakai `AppTransitions`. Path, redirect, dan konstruktor layar tetap. |
| `lib/main.dart` | Splash -> Pengenalan -> Aplikasi berganti dengan fade (`AnimatedSwitcher`), bukan potongan langsung. |
| `lib/screens/splash_screen.dart` | Memuat gambar layar berikutnya ke cache selagi splash berjalan. |
| `lib/screens/home_screen.dart` | Pop-up sambutan menunggu transisi selesai sebelum tampil. |
| `lib/widgets/feature_guide_host.dart` | Sorotan panduan menunggu transisi selesai, sehingga posisinya tepat. |
| `lib/screens/shell_screen.dart` | Pil aktif navbar berganti warna halus (`Container` -> `AnimatedContainer`). |

## Jenis transisi

- **slide** untuk halaman detail/layar penuh: login, register, artikel,
  hasil, notifikasi, pengingat, rekomendasi, edit profil, masukan. Masuk dari
  kanan, halaman di bawahnya ikut bergeser sepertiga layar (gaya Cupertino).
  Hanya transformasi, tanpa `saveLayer`, jadi ringan.
- **fade** untuk halaman akar (kerangka navbar dan Admin).
- **tab** untuk perpindahan menu navbar. Crossfade 220 ms di atas latar putih.
  Layar tab tidak punya latar sendiri, sehingga sebelumnya halaman lama bisa
  terlihat menembus halaman baru selama transisi.

## Mengubah kecepatan

Semua durasi ada di bagian atas `AppTransitions`
(`_slideIn`, `_slideOut`, `_fadeIn`, `_fadeOut`, `_tabIn`, `_tabOut`).

## Catatan

Tidak ada dependensi baru, `pubspec.yaml` tidak berubah.
Jalankan seperti biasa: `flutter clean && flutter pub get && flutter run`.
