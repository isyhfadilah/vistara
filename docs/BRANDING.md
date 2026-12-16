# Brand Guideline — Vistara

Panduan identitas visual dan UX untuk aplikasi mobile **Vistara** (katalog destinasi wisata & reservasi kunjungan). Dokumen ini menjadi acuan bersama agar tampilan seluruh halaman tetap konsisten, bersih, dan modern.

---

## 1. Identitas Brand

| Elemen | Detail |
|---|---|
| **Nama Produk** | **Vistara** |
| **Package Dart** | `vistara` |
| **Makna Nama** | Gabungan *Vista* (pemandangan luas) + *Nusantara*, serta *Vistāra* (Sanskerta: hamparan luas untuk dijelajahi) |
| **Tagline Utama** | *Jelajah destinasi, atur kunjunganmu.* |
| **Gaya Visual** | **Clean & Airy Modern** — ruang lega, kartu rounded lembut, fokus pada foto destinasi |
| **Kepribadian Brand** | Segar, modern, enerjik, ramah, dan terpercaya |

---

## 2. Palet Warna (Ocean Blue & Coral)

### Warna Utama & Aksen

| Peran | Nama | Hex | Penggunaan |
|---|---|---|---|
| **Primary** | Ocean Blue | `#0284C7` | Tombol utama, navigasi aktif, fokus input, link, ikon utama |
| **Primary Dark** | Deep Ocean | `#0369A1` | State hover/pressed, teks di atas permukaan biru muda |
| **Primary Soft** | Sky Mist | `#E0F2FE` | Container/badge aktif, background highlight ringan |
| **Secondary / Accent** | Warm Coral | `#F97316` | CTA aksen, highlight promo/populer, indikator penting |
| **Secondary Soft** | Peach Tint | `#FFEDD5` | Container badge aksen, tag sorotan |

### Warna Netral (Clean & Airy)

| Peran | Nama | Hex | Penggunaan |
|---|---|---|---|
| **Scaffold Background** | Cloud White | `#F8FAFC` | Latar belakang utama halaman |
| **Surface / Card** | Pure White | `#FFFFFF` | Kartu destinasi, bottom sheet, dialog, AppBar |
| **Surface Subtle** | Soft Slate | `#F1F5F9` | Isi input field, chip non-aktif, placeholder gambar |
| **Border / Divider** | Mist Border | `#E2E8F0` | Garis tepi kartu, divider, border input |
| **Text Primary** | Deep Slate | `#0F172A` | Judul, teks utama, angka harga/kuota |
| **Text Secondary** | Slate Gray | `#475569` | Deskripsi, lokasi, metadata |
| **Text Muted** | Cool Gray | `#94A3B8` | Placeholder input, caption, timestamp |

### Warna Semantik (Status Reservasi & Feedback)

| Status | Warna Utama | Background Badge | Teks Badge | Contoh Penggunaan |
|---|---|---|---|---|
| **Success** | `#10B981` | `#DCFCE7` | `#065F46` | Reservasi dikonfirmasi, aksi berhasil |
| **Warning** | `#F59E0B` | `#FEF3C7` | `#92400E` | Menunggu konfirmasi (*pending*) |
| **Error** | `#EF4444` | `#FEE2E2` | `#991B1B` | Dibatalkan, ditolak, error validasi/API |
| **Info** | `#0284C7` | `#E0F2FE` | `#075985` | Selesai (*completed*), informasi sistem |

---

## 3. Tipografi

Gunakan gaya sans-serif modern yang bersih dan mudah dipindai (siap ditingkatkan ke *Plus Jakarta Sans* bila ingin custom font, atau memakai font sistem default agar ringan).

| Level | Ukuran | Weight | Penggunaan |
|---|---|---|---|
| **Headline Large** | `28 sp` | Bold (`700`) | Judul utama halaman login / hero |
| **Headline Medium** | `22 sp` | Bold (`700`) | Judul halaman & nama destinasi di detail |
| **Title Large** | `18 sp` | SemiBold (`600`) | Judul AppBar, judul section |
| **Title Medium** | `16 sp` | SemiBold (`600`) | Nama destinasi pada kartu |
| **Body Large** | `15 sp` | Regular (`400`) | Deskripsi utama, teks form |
| **Body Medium** | `14 sp` | Regular (`400`) | Subjudul, alamat/lokasi, detail reservasi |
| **Label Large** | `14 sp` | SemiBold (`600`) | Teks tombol (*button*) |
| **Label Small** | `12 sp` | Medium (`500`) | Badge status, chip, caption |

---

## 4. Layout, Spacing, & Radius

- **Grid & Spacing:** Gunakan kelipatan `4 px` (`4, 8, 12, 16, 20, 24, 32`).
- **Margin Halaman:** `16 px` untuk mobile standar, `20–24 px` untuk halaman form/login.
- **Jarak antar kartu:** `12–16 px` agar tampilan terasa lega (*airy*).
- **Border Radius:**
  - Kartu destinasi & reservasi: `16 px`
  - Tombol & input field: `12 px`
  - Badge status & filter chip: `999 px` (pill) atau `10 px`
- **Elevation:** Hindari shadow berat. Gunakan kartu putih `#FFFFFF` di atas latar `#F8FAFC` dengan border halus `1 px` (`#E2E8F0`).

---

## 5. Prinsip UI/UX Vistara

1. **Photo-First untuk Destinasi:** Foto destinasi menjadi fokus utama kartu (rasio `16:10` atau `4:3`, `ClipRRect` halus, dengan placeholder loading & fallback ikon jika gambar gagal dimuat).
2. **Satu Aksi Utama per Layar:** Gunakan **Ocean Blue** (`FilledButton`) untuk aksi utama seperti *Masuk* atau *Buat Reservasi*, dan **Warm Coral** hanya untuk sorotan penting agar mata pengguna tidak lelah.
3. **Feedback Jelas di Setiap State:** Setiap halaman yang memuat API wajib menangani 4 kondisi: *loading*, *data tersedia*, *kosong (empty state)*, dan *error (dengan tombol Coba lagi)*.
4. **Responsif Web & Android:** Batasi lebar maksimum konten form/feed (`maxWidth: 480` untuk form, `maxWidth: 960` untuk katalog) agar nyaman dilihat baik di HP Android maupun di browser desktop.

---

## 6. Tone of Voice (Copywriting)

Gunakan bahasa Indonesia yang **ramah, ringkas, dan langsung ke aksi**:

- **Tombol aksi:** `Masuk`, `Buat Reservasi`, `Simpan Perubahan`, `Coba Lagi` (hindari kata yang terlalu teknis seperti `Submit` atau `Execute`).
- **Empty state:** `"Belum ada reservasi. Yuk, pilih destinasi favoritmu!"`
- **Error state:** `"Gagal memuat destinasi. Periksa koneksi lalu coba lagi."`

---

## 7. Implementasi di Kode

Semua token warna, tipografi, dan komponen tema diatur terpusat di [`lib/app/theme/app_theme.dart`](../lib/app/theme/app_theme.dart). Hindari menulis hex warna secara *hardcode* langsung di dalam widget; gunakan `Theme.of(context).colorScheme`, `Theme.of(context).textTheme`, atau konstanta `AppColors`.
