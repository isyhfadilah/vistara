# Persiapan Project Vistara

Panduan ini menyiapkan laptop dan repository agar tim dapat mulai mengembangkan aplikasi destinasi wisata dengan Flutter. Project saat ini baru memiliki kerangka Dart; Flutter SDK belum tersedia di komputer saat kerangka dibuat, sehingga langkah setup Android dan pengambilan dependency masih perlu dijalankan.

## 1. Teknologi yang dipakai

| Bagian | Teknologi | Kegunaan |
|---|---|---|
| Aplikasi mobile | Flutter + Dart | UI Android dan logika aplikasi |
| IDE | Visual Studio Code atau Android Studio | Menulis, menjalankan, dan debug aplikasi; pilih salah satu IDE utama |
| Android toolchain | Android Studio, Android SDK, Android Emulator | Build dan demo aplikasi Android |
| Version control | Git + GitHub | Branch, review perubahan, repository pengumpulan |
| Navigasi | `go_router` | Route dan pengalihan sesudah login berdasarkan role |
| State management | `flutter_riverpod` | State UI, request async, dan dependency injection |
| HTTP/API | `dio` | REST API, timeout, interceptor, dan multipart upload |
| Penyimpanan token | `flutter_secure_storage` | Menyimpan token sesi dengan secure storage platform |
| Pilih foto | `image_picker` | Memilih foto destinasi dari galeri |
| Foto jaringan | `cached_network_image` | Menampilkan gambar dari URL API dengan loading/error |
| Analisis kode | `flutter_lints` | Aturan lint Dart/Flutter |

Dependency tersebut sudah tercantum pada `pubspec.yaml`. Biarkan Pub memilih versi yang memenuhi constraint dan commit `pubspec.lock` setelah `flutter pub get`, supaya dependency yang dipakai kedua anggota sama.

## 2. Instalasi di Windows

### Prasyarat

1. Pasang [Git for Windows](https://git-scm.com/download/win).
2. Pasang [Visual Studio Code](https://code.visualstudio.com/) atau [Android Studio](https://developer.android.com/studio). VS Code lebih ringan untuk menulis Dart; Android Studio tetap dibutuhkan untuk Android SDK dan emulator.
3. Sediakan ruang disk untuk Flutter SDK, Android SDK, dan satu emulator. Unduhan platform dan emulator cukup besar.

### Pasang Flutter SDK

Gunakan kanal **stable**. Pilih salah satu:

- **VS Code:** pasang extension Flutter (extension Dart akan ikut digunakan), lalu jalankan `Flutter: New Project` atau `Flutter: Locate SDK` dari Command Palette dan ikuti opsi unduh SDK.
- **Manual:** unduh bundle Windows dari [panduan instalasi resmi Flutter](https://docs.flutter.dev/install/manual), ekstrak misalnya ke `C:\src\flutter` atau `%USERPROFILE%\develop\flutter`, lalu tambahkan folder `bin` Flutter ke User `Path`, contohnya `C:\src\flutter\bin`.

Hindari lokasi SDK di `Program Files`, OneDrive, atau folder dengan spasi/karakter khusus. Tutup lalu buka ulang terminal setelah mengubah `Path`. Flutter SDK sudah membawa Dart SDK.

Verifikasi di PowerShell baru:

```powershell
flutter --version
dart --version
flutter doctor -v
```

## 3. Siapkan repository sebagai aplikasi Flutter

Buka PowerShell di root repository:

```powershell
Set-Location 'C:\Users\Lenovo\orca\projects\mobile-community'
git status --short
```

Kerangka awal sudah memiliki `pubspec.yaml`, `lib/`, dan konfigurasi Dart, tetapi belum memiliki folder platform Android hasil generator Flutter. Setelah Flutter siap:

```powershell
flutter create --project-name vistara --platforms=android .
flutter pub get
flutter doctor -v
flutter devices
flutter run
```

Periksa hasil generator agar perubahan `pubspec.yaml` tidak menghapus dependency yang sudah ada. Base URL API sudah diatur sebagai default di `lib/core/config/app_config.dart`; jika perlu override:

```powershell
flutter run --dart-define=API_BASE_URL=https://mobile-api.dimasfrmnsyh.my.id/api/v1
```

Jangan commit token, password, atau konfigurasi rahasia. Kredensial akun demo tersedia pada contoh request login di dokumentasi API dosen; jangan menaruhnya di source code atau README.

## 4. Struktur folder yang dituju

Gunakan pola **feature-first**: kode dikelompokkan berdasarkan fitur, dan lapisan dibuat di dalam fitur ketika memang diperlukan. Dengan dua anggota tim, pola ini memudahkan kerja paralel tanpa membuat terlalu banyak abstraction kosong.

```text
lib/
  main.dart
  app/
    app.dart
    router/
      app_router.dart
    theme/
      app_theme.dart
  core/
    config/
      app_config.dart
    network/
      dio_client.dart
      api_exception.dart
    storage/
      token_storage.dart
    widgets/
      async_state_view.dart
      app_error_view.dart
  features/
    auth/
      data/                 # auth API, DTO, repository implementation
      domain/               # user/session model dan kontrak bila diperlukan
      presentation/
        pages/              # login
        providers/          # auth/session state
        widgets/
    destinations/
      data/                 # endpoint, mapping JSON, repository
      domain/               # destination model/kontrak bila diperlukan
      presentation/
        pages/              # katalog, detail, admin form/list
        providers/
        widgets/
    reservations/
      data/
      domain/
      presentation/
        pages/              # form, riwayat, detail
        providers/
        widgets/
    admin/
      presentation/         # dashboard/pantau reservasi jika dibuat
```

### Batas tanggung jawab

- `app/`: merangkai app, route, tema; tidak berisi request API.
- `core/network/`: konfigurasi Dio, interceptor bearer token, dan pemetaan error HTTP umum.
- `core/storage/`: baca/tulis/hapus token; fitur lain tidak mengakses secure storage langsung.
- `features/<nama>/data/`: request endpoint, parsing JSON/DTO, dan implementasi repository.
- `features/<nama>/domain/`: model/aturan bisnis independen dari Flutter atau Dio, bila pemisahan membantu.
- `features/<nama>/presentation/`: halaman/widget dan state yang ditampilkan.
- Jangan membuat `use_case`, interface, atau lapisan tambahan hanya demi folder. Tambahkan saat ada manfaat nyata atau tim memerlukan batas kontrak.

## 5. Aturan API untuk kelompok 4

Detail lengkap ada di [`API.md`](API.md). Hal penting sebelum coding:

- Base URL: `https://mobile-api.dimasfrmnsyh.my.id/api/v1`.
- Login `POST /auth/login`; cek sesi dan role melalui `GET /auth/me`; logout melalui `POST /auth/logout`.
- Server menentukan kelompok dari akun. Gunakan akun Kelompok 4; jangan mengirim atau mengarang `groupId` atau `role` saat login.
- Destinasi: `GET /destinations` dengan query `search`, `page`, `limit`; detail `GET /destinations/{id}`; Admin create `POST`, edit `PATCH`, arsip `DELETE`.
- Foto create/update memakai multipart field `image`; create mensyaratkan foto JPEG/PNG/WebP maksimal 5 MiB. JSON dapat dipakai untuk edit field tanpa foto.
- Reservasi: User membuat lewat `POST /reservations` dengan `destinationId`, `visitDate`, `people`. User hanya melihat miliknya, Admin melihat reservasi kelompoknya.
- Admin dapat mengubah status melalui `PATCH /reservations/{id}/status` sesuai transisi yang didukung API.
- Gunakan ID dari hasil API. Tangani status `400`, `401`, `403`, `404`, `409`, dan envelope respons `success/data`.

## 6. Standar coding dan Git tim

- Nama aplikasi untuk UI: **Vistara**. Nama package Dart yang direncanakan: `vistara`.
- Nama file Dart `snake_case.dart`; class/widget `PascalCase`; variable/function `lowerCamelCase`.
- Satu file punya satu tanggung jawab utama; ekstrak widget saat bagian UI punya fungsi/nama yang jelas.
- Jangan memanggil Dio dari widget. UI menggunakan provider/controller/repository yang sesuai.
- Jangan menyimpan data destinasi/reservasi utama dalam array lokal. Data contoh hanya untuk rancangan UI sementara dan diganti saat endpoint aktif.
- Gunakan branch kecil, misalnya `feature/auth`, `feature/destination-catalog`, `feature/reservation-form`; review perubahan bersama sebelum digabung.
- Format sebelum commit dengan `dart format lib` dan periksa masalah kode dengan `flutter analyze`.
- Setelah dependency berhasil diunduh, commit `pubspec.lock`. Abaikan `.dart_tool/`, `build/`, `android/local.properties`, dan file rahasia lokal.

## 7. Checklist siap mulai coding

- [ ] Git, Flutter stable, dan Dart terdeteksi di terminal.
- [ ] Android Studio, Android SDK, command-line tools, emulator terpasang.
- [ ] `flutter doctor -v` tidak menunjukkan blocker pada Flutter/Android toolchain.
- [ ] `flutter devices` menunjukkan emulator atau perangkat Android.
- [ ] Folder Android sudah dibuat dengan `flutter create`.
- [ ] `flutter pub get` berhasil dan `pubspec.lock` terbentuk.
- [ ] Aplikasi kerangka berhasil dibuka di emulator.
- [ ] Base URL dan kontrak API tersedia di `docs/API.md`.
- [ ] Nama UI dan package disepakati sebagai Vistara/`vistara`.
- [ ] Kedua anggota memahami struktur folder dan aturan format.

## Referensi

- [Instal Flutter](https://docs.flutter.dev/install)
- [Instal manual Flutter di Windows](https://docs.flutter.dev/install/manual)
- [Tambah Flutter ke PATH](https://docs.flutter.dev/install/add-to-path)
- [Setup Android untuk Flutter](https://docs.flutter.dev/platform-integration/android/setup)
- [Dokumentasi API Mobile Community Solution](https://mobile-api.dimasfrmnsyh.my.id/api-docs/)
