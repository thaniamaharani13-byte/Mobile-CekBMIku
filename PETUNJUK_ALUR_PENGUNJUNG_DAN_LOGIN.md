# Alur Pengunjung dan Login — CekBMIku

1. Splash animasi → 5 slide pengenalan (4 fitur + layar Mulai).
2. Tekan **Mulai** → Beranda dengan bottom sheet sambutan putih dan tombol **Mulai Menjelajah**.
3. Tekan **Mulai Menjelajah** → tutorial Beranda 5 langkah (Cek BMI, Fitur Cepat, Progres, Artikel, dan Navigasi).
4. Tekan **Selesai** atau **Lewati** → Beranda tanpa overlay. Tutorial ditandai selesai untuk instalasi yang sama.
5. Sebelum login: kartu BMI menampilkan belum ada data, progres 0%; menu terlihat sebagai pratinjau, tetapi saat ditekan membuka Login yang menyediakan pilihan Daftar. Isian email dan password kosong.
6. Setelah Login: pengguna diteruskan ke fitur yang tadi diminta; semua fitur tersedia menurut peran pengguna. Register kembali ke Login.

Akses halaman fitur juga dilindungi pada GoRouter, bukan hanya pada tombol.

## Uji di Android Studio

```powershell
flutter pub get
flutter analyze
flutter run -d emulator-5554
```

Untuk menguji tutorial ulang pada emulator yang sudah pernah menyelesaikan tutorial versi sebelumnya, revisi ini menggunakan penanda `cekbmiku_home_tour_completed_v2`. Jika tutorial versi ini sudah selesai, tidak muncul lagi otomatis saat kembali ke Beranda.
