# Kontrak API Vistara — Kelompok 4

Sumber: [Swagger API Mobile Community Solution](https://mobile-api.dimasfrmnsyh.my.id/api-docs/)

## Base URL dan autentikasi

- Base URL: `https://mobile-api.dimasfrmnsyh.my.id/api/v1`
- Login: `POST /auth/login` dengan JSON `{ "email": "...", "password": "..." }`.
- Token ada di `data.token` pada respons sukses. Kirim untuk endpoint terlindungi sebagai `Authorization: Bearer <token>`.
- Profil sesi: `GET /auth/me`. Gunakan `data.role` dan `data.groupId` dari server untuk menentukan tampilan/izin.
- Logout: `POST /auth/logout`; API membatalkan token saat ini. Token berlaku 8 jam.
- Jangan kirim `role` atau `groupId` saat login. Server menentukan kelompok dari akun. Gunakan akun Kelompok 4; akses ke modul kelompok lain ditolak `403`.
- Respons sukses menggunakan envelope `{ "success": true, "data": ..., "meta"?: ... }`.

## Akun demo kelompok 4

Swagger menyediakan akun `admin4@community.test` dan akun user dengan pola `user4@community.test` (juga akun tambahan kelompok 4). Password demo tercantum di contoh request login pada Swagger. Jangan menaruh password atau token di source code maupun Git.

## Destinasi

Semua route di bawah memerlukan bearer token. `GET /destinations` dapat dipakai User maupun Admin.

| Method dan path | Akses | Fungsi |
|---|---|---|
| `GET /destinations?page=1&limit=20&search=...` | Kelompok 4 | Daftar/pencarian. `page` minimal 1, `limit` 1–100, `search` maksimal 200 karakter. |
| `GET /destinations/{id}` | Kelompok 4 | Detail destinasi aktif. ID adalah UUID dari respons API. |
| `POST /destinations` | Admin kelompok 4 | Buat destinasi. `multipart/form-data`; wajib `name`, `location`, `price`, `image`; opsional `description`. |
| `PATCH /destinations/{id}` | Admin kelompok 4 | Edit field dan/atau gambar. Bisa `multipart/form-data` untuk foto atau `application/json` untuk field teks. |
| `DELETE /destinations/{id}` | Admin kelompok 4 | Arsipkan destinasi; riwayat reservasi tetap ada. |

Batas field dari Swagger: `name` dan `location` 1–200 karakter; `price` integer 0–10.000.000; `description` maksimal 5000 karakter. Gambar JPEG/PNG/WebP maksimal 5 MiB dan wajib saat membuat destinasi.

## Reservasi wisata

| Method dan path | Akses | Fungsi |
|---|---|---|
| `GET /reservations?page=1&limit=20` | User/Admin kelompok 4 | User melihat reservasi miliknya; Admin melihat seluruh reservasi kelompok. |
| `POST /reservations` | User kelompok 4 | Buat reservasi. JSON wajib `destinationId` (UUID), `visitDate` (date-time mendatang), `people` (integer 1–100). |
| `GET /reservations/{id}` | Sesuai hak akses | Detail reservasi. |
| `PATCH /reservations/{id}/status` | Admin | Ubah status: `PENDING → CONFIRMED` atau `CANCELLED`; `CONFIRMED → COMPLETED`. Body JSON `{ "status": "..." }`. |

Ambil ID destinasi dari endpoint daftar/detail; jangan menebak UUID. Status reservasi dan validasi akhir tetap ditentukan server. Tangani setidaknya status HTTP `400`, `401`, `403`, `404`, dan `409` sebagai error yang bisa ditampilkan dengan jelas.

## Catatan integrasi Flutter

- Gunakan `Dio` dengan base URL di atas. Tambahkan bearer token pada request setelah login; kecualikan `POST /auth/login`.
- Simpan token memakai `TokenStorage`; setelah `401`, hapus sesi dan arahkan user ke login.
- Untuk create/update foto, gunakan `FormData` dan field file bernama `image`. Untuk edit tanpa foto, JSON juga didukung.
- URL gambar pada data destinasi bersifat publik menurut deskripsi Swagger; render URL dari respons API, bukan nama file lokal.
- Saat parsing, periksa bentuk objek `data` dan item `meta` langsung dari respons server; Swagger hanya mendokumentasikan envelope umum.
