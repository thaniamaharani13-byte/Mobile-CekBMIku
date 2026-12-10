# CekBMIKu Flutter — Course Aligned Version

Versi ini merupakan refactor dari project CekBMIKu agar sesuai materi kuliah:

- Flutter + Dart
- BLoC / Cubit untuk state management
- `go_router` untuk navigation & routing
- `ShellRoute` untuk persistent bottom navigation
- Nested routing
- Data transit ke detail
- `await context.push<T>()` + `context.pop(result)`
- Redirect / auth guard
- SharedPreferences sebagai local persistence

## Desain UI/UX (Figma)

Desain antarmuka aplikasi CekBMIKu dibuat menggunakan Figma.

🔗 [Lihat Desain Mobile CekBMIKu](https://www.figma.com/design/WZsH5wGFQL7y2Y7dDT5zCn/Mobile_CekBMIku?node-id=0-1&t=KIiP0jjhBuhWN5Vz-1)

## Struktur penting

```text
lib/
├── blocs/
│   ├── auth/
│   └── bmi/
├── cubits/
│   ├── admin/
│   ├── article/
│   ├── feedback/
│   ├── profile/
│   └── register/
├── router/
│   ├── app_router.dart
│   ├── app_transitions.dart
│   └── go_router_refresh_stream.dart
├── screens/
├── services/
├── models/
├── widgets/
└── main.dart
```

## Login admin demo

- username: `admin`
- password: `admin123`

## Cara menjalankan

1. Buka folder project di Android Studio.
2. Jalankan:

```bash
flutter clean
flutter pub get
flutter run
```

3. Pilih emulator Android.

> Jika build gagal karena Java 25 + Gradle 8.x, arahkan Flutter ke JDK 21.

Baca `ARCHITECTURE_NOTES.md` untuk pemetaan konsep materi kuliah ke kode.
