# CekBMIku Backend — Langkah 1: Docker + Laravel + MySQL

Bagian Nathania: Laravel REST API, endpoint, autentikasi, Docker, dan integrasi sistem.

## Peta langkah

| # | Langkah | Hasil | Status |
|---|---|---|---|
| 1 | Docker + Laravel + MySQL | Server Laravel jalan di `localhost:8000` | **Sekarang** |
| 2 | Migration & model | Tabel sesuai data aplikasi Flutter | |
| 3 | Autentikasi (Sanctum) | Register, login, logout, profil, peran admin | |
| 4 | Endpoint CRUD | BMI, target, favorit, masukan, artikel, FAQ, tentang, pengguna | |
| 5 | Integrasi Flutter | Aplikasi memakai API, bukan SharedPreferences | |
| 6 | Pengujian & finalisasi | Postman/feature test, Docker siap demo, bahan laporan | |

### Rancangan endpoint (dari data yang dipakai aplikasi sekarang)

Prefix `/api/v1`. Semua balasan JSON.

| Fitur di aplikasi | Endpoint |
|---|---|
| Daftar / Masuk / Keluar / Profil | `POST /auth/register`, `POST /auth/login`, `POST /auth/logout`, `GET /auth/me` |
| Ubah profil | `PUT /profile` |
| Kalkulator & Riwayat BMI | `POST /bmi`, `GET /bmi`, `GET /bmi/{id}`, `DELETE /bmi/{id}` |
| Target BMI / berat | `GET /goal`, `PUT /goal` |
| Artikel, FAQ, Tentang | `GET /articles`, `GET /articles/{id}`, `GET /faqs`, `GET /about` |
| Artikel favorit | `GET /favorites`, `PUT /favorites/{articleId}` |
| Masukan | `POST /feedback` |
| Admin | `/admin/articles`, `/admin/faqs`, `PUT /admin/about`, `/admin/users`, `GET /admin/feedback` |

Catatan: aplikasi sekarang menyimpan password apa adanya di perangkat. Di backend
password akan di-hash (bcrypt) dan akun admin dibuat lewat seeder, bukan lagi
`admin / admin123` yang tertanam di kode Flutter.

---

## Langkah 1 — yang dikerjakan

### Yang perlu terpasang
- **Docker Desktop** (Windows), dalam keadaan *running*.
- Git. PHP dan Composer **tidak** perlu dipasang di komputer, semuanya jalan di dalam Docker.

### 1. Siapkan folder
Ekstrak paket ini, lalu buka PowerShell **di dalam folder `cekbmiku-backend`**:

```powershell
mkdir src
```

Folder `src` harus kosong. Di sinilah proyek Laravel akan dibuat.

### 2. Bangun image PHP
```powershell
docker compose build
```
Pertama kali butuh beberapa menit (mengunduh PHP, Nginx, MySQL, phpMyAdmin).

### 3. Buat proyek Laravel
```powershell
docker compose run --rm app composer create-project laravel/laravel .
```
Perintah ini juga menyalakan MySQL otomatis. Tunggu sampai muncul tulisan selesai.

### 4. Arahkan Laravel ke MySQL
Buka `src/.env`, cari bagian database, lalu ubah/hilangkan tanda `#` sehingga seperti ini:

```env
APP_NAME=CekBMIku
APP_URL=http://localhost:8000

DB_CONNECTION=mysql
DB_HOST=db
DB_PORT=3306
DB_DATABASE=cekbmiku
DB_USERNAME=cekbmiku
DB_PASSWORD=secret
```

`DB_HOST` harus **`db`** (nama layanan di Docker), bukan `127.0.0.1`.

### 5. Nyalakan semua layanan dan buat tabel awal
```powershell
docker compose up -d
docker compose exec app php artisan migrate
```

### 6. Periksa
| Alamat | Yang seharusnya tampil |
|---|---|
| http://localhost:8000 | Halaman sambutan Laravel |
| http://localhost:8081 | phpMyAdmin, database `cekbmiku` berisi tabel `users`, `migrations`, dst |

Pastikan semua kontainer hidup:
```powershell
docker compose ps
```
Harus ada 4 layanan berstatus `running` (`db` berstatus `healthy`).

### Bukti untuk laporan
Ambil tangkapan layar: (1) `docker compose ps`, (2) halaman Laravel di `localhost:8000`,
(3) daftar tabel di phpMyAdmin.

---

## Jika ada masalah

| Gejala | Penyebab / solusi |
|---|---|
| `Project directory "/var/www/html/." is not empty` | Folder `src` tidak kosong. Kosongkan lalu ulangi langkah 3. |
| `SQLSTATE[HY000] [2002]` saat `migrate` | `DB_HOST` di `src/.env` bukan `db`. |
| `Access denied for user` | Password di `.env` tidak sama dengan `docker-compose.yml` (default `secret`). Jika sudah terlanjur dibuat dengan password lain: `docker compose down -v` lalu ulangi mulai langkah 5 (ini menghapus isi database). |
| `port is already allocated` | Port 8000 / 8081 / 3307 dipakai program lain. Ubah angka sebelum titik dua di bagian `ports:` pada `docker-compose.yml`. |
| `db` lama tidak `healthy` | Normal 20–40 detik saat pertama kali. Jalankan `docker compose ps` lagi. |
| Laravel menampilkan error izin `storage` | `docker compose exec app chmod -R 775 storage bootstrap/cache` |

## Perintah harian
```powershell
docker compose up -d        # nyalakan
docker compose down         # matikan (data database tetap)
docker compose exec app bash   # masuk ke kontainer PHP
docker compose exec app php artisan <perintah>
docker compose logs -f web  # lihat log
```

## Jika repo Laravel milik tim sudah ada
Jangan jalankan langkah 3. Salin isi proyek Laravel yang sudah ada ke folder `src`, lalu:
```powershell
docker compose run --rm app composer install
```
dan lanjut dari langkah 4. Kabari saya, karena migration dari temanmu perlu
disamakan dengan data aplikasi di Langkah 2 supaya tidak ada tabel ganda.

---

## Susunan folder
```
cekbmiku-backend/
├── docker-compose.yml        # app (PHP-FPM), web (Nginx), db (MySQL), phpmyadmin
├── docker/
│   ├── php/Dockerfile        # PHP 8.3 + ekstensi Laravel + Composer
│   ├── php/local.ini
│   └── nginx/default.conf
└── src/                      # proyek Laravel (dibuat di langkah 3)
```

## Selesai Langkah 1 jika
- [ ] `localhost:8000` menampilkan Laravel
- [ ] phpMyAdmin menampilkan database `cekbmiku` berisi tabel hasil `migrate`

Kalau sudah, kabari saya (boleh sertakan tangkapan layar atau pesan error), lalu kita lanjut Langkah 2.
