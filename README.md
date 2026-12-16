# Vistara

Aplikasi Flutter untuk katalog destinasi wisata dan reservasi sebagai project Mobile Community Solution.

Kontrak endpoint tema Kelompok 4 ada di [`docs/API.md`](docs/API.md). Dokumentasi interaktif: <https://mobile-api.dimasfrmnsyh.my.id/api-docs/>.

Panduan instalasi, struktur folder, dan aturan coding ada di [`docs/PERSIAPAN-PROYEK.md`](docs/PERSIAPAN-PROYEK.md).

## Mulai menjalankan

1. Pasang Flutter SDK dan Android Studio, lalu pastikan `flutter` tersedia di PATH.
2. Jalankan `flutter create --project-name vistara --platforms=android .` untuk membuat berkas platform Android.
3. Jalankan `flutter pub get`.
4. Jalankan `flutter run` (base URL API kelompok 4 sudah ada di konfigurasi; detail ada di [`docs/API.md`](docs/API.md)).

Tombol masuk dan halaman destinasi saat ini hanya kerangka UI; autentikasi dan data belum disambungkan ke API. Jangan masukkan token atau kredensial ke repository.

## Struktur kode

```text
lib/
  app/                 # komposisi aplikasi, router, tema
  core/                # config, networking, penyimpanan token, widget umum
  features/
    auth/
      data/            # sumber API dan repository autentikasi
      domain/          # model dan kontrak use case bila diperlukan
      presentation/    # halaman dan state autentikasi
    destinations/      # katalog, detail, CRUD admin; tiap feature punya layer serupa
    reservations/      # pembuatan dan riwayat reservasi
    admin/             # dashboard dan daftar reservasi admin bila API mendukung
```

## Aturan kontribusi tim

- Kerjakan satu feature per branch; gunakan nama seperti `feature/auth-api` atau `feature/destination-admin`.
- Semua request HTTP melewati `core/network`; jangan memanggil API langsung dari widget.
- Parsing JSON dan pemetaan error berada di layer `data`; UI menerima model/state yang sudah siap ditampilkan.
- Pisahkan `data`, `domain`, dan `presentation` di dalam feature ketika ada alur nyata. Hindari membuat abstraction kosong sebelum API diketahui.
- Token hanya dikelola melalui `TokenStorage`; jangan simpan token di `SharedPreferences` atau source code.
- Samakan kontrak antar anggota: model, nama route, field API, dan state loading/error sebelum menggabungkan pekerjaan.
- Gunakan `snake_case` untuk nama file dan class `PascalCase`. Format dengan `dart format`.

## Dependency awal

- `go_router`: navigasi deklaratif dan pengalihan berdasarkan sesi/role.
- `flutter_riverpod`: state dan dependency injection.
- `dio`: request REST, timeout, interceptor, dan multipart upload.
- `flutter_secure_storage`: penyimpanan token sesi.
- `image_picker`: memilih foto destinasi dari galeri.
- `cached_network_image`: menampilkan foto dari URL dengan placeholder/error state.

Versi dependency disimpan di `pubspec.yaml`; setelah Flutter tersedia, jalankan `flutter pub get` agar `pubspec.lock` terbentuk dan commit file lock itu.
