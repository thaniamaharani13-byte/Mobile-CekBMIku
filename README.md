# CekBMIKu Mobile

Aplikasi Android untuk menghitung **Body Mass Index (BMI)**, memantau riwayat dan target berat badan, serta menerima artikel dan rekomendasi gaya hidup sehat sesuai kategori BMI pengguna.

CekBMIKu Mobile adalah pengembangan dari website CekBMIKu (2025). Proyek ini disusun untuk mata kuliah **Pemrograman Aplikasi Bergerak**, Program Studi S1 Sistem Informasi, Universitas Negeri Surabaya (2026).

## Fitur Utama

**Aplikasi pengguna (Flutter)**
- Onboarding dan tutorial interaktif
- Registrasi, login, dan sesi login yang tetap tersimpan selama token masih valid
- Kalkulator BMI dan estimasi berat badan ideal (rumus Broca)
- Riwayat pemeriksaan beserta grafik perkembangan
- Target berat badan dan ProgresBMIku
- Rekomendasi makanan, vitamin, aktivitas fisik, dan gaya hidup per kategori BMI
- Artikel kesehatan dan artikel favorit
- Notifikasi artikel baru melalui Firebase Cloud Messaging (FCM), dikirim hanya kepada pengguna yang kategori BMI-nya sesuai
- Pengingat pemeriksaan BMI setiap tujuh hari
- Profil dengan tanggal lahir (umur dihitung otomatis) dan foto profil
- FAQ, tentang aplikasi, dan masukan pengguna

**Panel admin (web)**
- Kelola artikel (draft/published), rekomendasi, FAQ, dan konten tentang aplikasi
- Lihat data pemeriksaan BMI, masukan, dan pengguna

## Teknologi

| Bagian | Teknologi |
|---|---|
| Aplikasi mobile | Flutter, Dart |
| State management | BLoC / Cubit (`flutter_bloc`) |
| Navigasi | `go_router` (ShellRoute, nested routing, redirect/auth guard) |
| Penyimpanan lokal | SharedPreferences |
| Backend | Laravel, REST API (`/api/v1`) |
| Autentikasi API | Laravel Sanctum (token Bearer) |
| Database | MySQL 8 |
| Notifikasi | Firebase Cloud Messaging (FCM) |
| Lingkungan pengembangan | Docker, Nginx, phpMyAdmin |

## Desain UI/UX (Figma)

Desain antarmuka aplikasi dibuat menggunakan Figma.

🔗 [Lihat Desain Mobile CekBMIKu](https://www.figma.com/design/WZsH5wGFQL7y2Y7dDT5zCn/Mobile_CekBMIku?node-id=0-1&t=KIiP0jjhBuhWN5Vz-1)

## Struktur Repository

```text
Mobile-CekBMIku/
├── backend/                 # Backend Laravel (REST API + panel admin)
│   ├── app/
│   │   ├── Http/Controllers/Api/V1/
│   │   └── Services/        # ArticleNotificationService, PushNotificationService
│   ├── routes/api.php
│   └── docker-compose.yml
├── lib/                     # Aplikasi Flutter
│   ├── blocs/
│   │   ├── auth/
│   │   └── bmi/
│   ├── cubits/
│   │   ├── admin/
│   │   ├── article/
│   │   ├── feedback/
│   │   ├── profile/
│   │   └── register/
│   ├── router/
│   │   ├── app_router.dart
│   │   ├── app_transitions.dart
│   │   └── go_router_refresh_stream.dart
│   ├── screens/
│   ├── services/            # api_store.dart, push_service.dart
│   ├── models/
│   ├── widgets/
│   └── main.dart
└── README.md
```

Pemetaan konsep materi kuliah ke kode ada di `ARCHITECTURE_NOTES.md`.

## Cara Menjalankan

### 1. Backend (Laravel + Docker)

Pastikan **Docker Desktop** sudah berjalan ("Engine running").

```bash
cd backend
cp .env.example .env          # lalu sesuaikan konfigurasi database dan Firebase
docker compose up -d
docker compose ps             # cek nama service Laravel dan port yang dipakai
docker compose exec app composer install
docker compose exec app php artisan key:generate
docker compose exec app php artisan migrate
```

> Ganti `app` dengan nama service Laravel yang tampil di `docker compose ps`.

- **Database:** impor struktur database `cekbmiku` melalui phpMyAdmin (default `http://localhost:8081`), lalu jalankan `php artisan migrate` untuk tabel tambahan.
- **Firebase:** simpan file kredensial service account Firebase di backend, lalu isi path-nya di `.env`.
- **Cek endpoint API:**
  ```bash
  docker compose exec app php artisan route:list --path=api
  ```

### 2. Aplikasi Flutter

1. Buka folder project di Android Studio atau VS Code.
2. Letakkan file `google-services.json` dari Firebase Console di `android/app/`.
3. Sesuaikan base URL API di layanan API aplikasi (folder `lib/services/`). Untuk emulator Android, gunakan `http://10.0.2.2:<port>/api/v1`.
4. Jalankan:

```bash
flutter clean
flutter pub get
flutter run
```

> Jika build gagal karena Java 25 + Gradle 8.x, arahkan Flutter ke JDK 21.

## Ringkasan Endpoint API

Semua endpoint memakai prefix `/api/v1`. Endpoint selain `ping`, `auth/register`, dan `auth/login` membutuhkan token Bearer.

| Method | Endpoint | Fungsi |
|---|---|---|
| GET | `/ping` | Cek koneksi |
| POST | `/auth/register`, `/auth/login` | Registrasi dan login |
| GET / POST | `/auth/me`, `/auth/logout` | Data akun dan logout |
| PUT, POST / DELETE | `/profile`, `/profile/photo` | Profil dan foto profil |
| GET / POST / DELETE | `/bmi`, `/bmi/{id}` | Riwayat dan simpan hasil BMI |
| GET / PUT / DELETE | `/goal` | Target berat badan |
| GET | `/recommendations` | Rekomendasi per kategori BMI |
| GET | `/articles`, `/articles/{id}` | Artikel |
| GET / PUT | `/favorites`, `/favorites/{articleId}` | Artikel favorit |
| GET / PATCH / POST / DELETE | `/notifications/...` | Notifikasi |
| POST | `/device-tokens`, `/device-tokens/revoke` | Registrasi dan pencabutan token FCM |
| GET / PUT | `/reminder` | Pengingat |
| GET / POST | `/faqs`, `/about`, `/feedback` | FAQ, tentang aplikasi, masukan |
| — | `/admin/...` | Endpoint panel admin |

## Keamanan

Jangan commit file berikut ke repository:

- `backend/.env`
- File kredensial service account Firebase (`*.json`)
- `android/app/google-services.json`
- Ekspor database (`*.sql`) yang berisi data akun

Pastikan semuanya tercantum di `.gitignore`.

## Tim Pengembang

| Nama | NIM |
|---|---|
| Naila Zazkia Rizqina | 24051214005 |
| Ferisca Aprilia Putri | 24051214006 |
| Nathania Dewinta Maharani | 24051214015 |
| Vania Aisha Nova Permatasari | 24051214024 |

Program Studi S1 Sistem Informasi, Fakultas Teknik, Universitas Negeri Surabaya — 2026
