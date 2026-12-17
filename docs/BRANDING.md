# Brand Guideline — Vistara

Panduan identitas visual dan UX untuk aplikasi mobile **Vistara** (katalog destinasi wisata & reservasi kunjungan). Dokumen ini menjadi acuan bersama agar tampilan seluruh halaman tetap konsisten, bersih, hangat, dan modern.

---

## 1. Identitas Brand

| Elemen | Detail |
|---|---|
| **Nama Produk** | **Vistara** |
| **Package Dart** | `vistara` |
| **Makna Nama** | Gabungan *Vista* (pemandangan luas) + *Nusantara*, serta *Vistāra* (Sanskerta: hamparan luas untuk dijelajahi) |
| **Tagline Utama** | *Jelajah destinasi, atur kunjunganmu.* |
| **Gaya Visual** | **Clean & Airy Modern** — ruang lega, kartu rounded lembut, fokus pada foto destinasi |
| **Kepribadian Brand** | Hangat, modern, *inviting*, estetik, dan memudahkan |

---

## 2. Asal Muasal, Filosofi, & Panduan UI/UX Logo

### Asal Muasal Nama & Konsep
Logo **Vistara** lahir dari dua akar makna:
- **Vista + Nusantara:** *Vista* (berasal dari bahasa Italia/Latin *videre*) berarti pemandangan atau panorama yang membentang luas; digabung dengan *Nusantara* sebagai representasi destinasi wisata Indonesia.
- **Vistāra (Sanskerta):** Bermakna *hamparan luas* dan *eksplorasi*, menggambarkan semangat menemukan tempat-tempat baru untuk dikunjungi.

Dari gagasan tersebut, logo dirancang sebagai **Custom Travel Wordmark (`vistara`)** tanpa emblem terpisah—mengubah titik huruf **`i`** menjadi **Pin Destinasi (*Location Pin*)** dan menghubungkan **`v` → `i`** dengan lengkungan rute perjalanan yang juga membentuk senyuman hangat. Sekali lihat, pengguna langsung menangkap bahwa **Vistara** adalah aplikasi **destinasi wisata**.

### Makna Setiap Elemen Wordmark

| Elemen | Makna |
|---|---|
| **Pin Destinasi (*Location Pin*) sebagai Titik Huruf `i`** | Menjadi *signature* utama yang langsung mengomunikasikan **lokasi & destinasi wisata** tanpa perlu ikon tambahan di luar nama. |
| **Lengkungan Rute dari `v` ke `i` (*Travel Route Smile*)** | Melambangkan **perjalanan dari titik berangkat menuju destinasi tujuan**, sekaligus membentuk lengkung **senyuman ramah** (pengalaman liburan yang menyenangkan). |
| **Huruf `v` Terbuka Lebar (*Wide Horizon*)** | Melambangkan bentang cakrawala luas (*vista*) dan keterbukaan untuk menjelajahi tempat baru. |
| **Tipografi *Lowercase* `vistara` yang Lega (*Open Counters*)** | Mencerminkan gaya UI *Clean & Airy Modern*—ringan, hangat, modern, dan tajam di segala ukuran layar. |
| **Monogram App Icon `vi`** | Diambil langsung dari huruf `v` + `i` (dengan Pin Destinasi & lengkung rute) sehingga 100% seragam antara logo utama, favicon web, dan ikon launcher Android. |
| **Travel Sky Blue (`#0284C7 → #1D63ED`) & Sunlit Amber (`#F59E0B`)** | Langit & laut Nusantara yang segar dan terpercaya, dipadukan dengan kilau matahari tropis pada pin lokasi dan lengkung rute perjalanan. |

### Aset & Varian Logo (SVG + PNG)

| Varian | File | Kegunaan |
|---|---|---|
| **Primary Light** | [`vistara_logo.png`](../assets/branding/vistara_logo.png) · [`.svg`](../assets/branding/vistara_logo.svg) | Penggunaan utama di latar putih/terang |
| **Dark Surface** | [`vistara_logo_dark.png`](../assets/branding/vistara_logo_dark.png) · [`.svg`](../assets/branding/vistara_logo_dark.svg) | Dark mode, footer gelap, slide presentasi gelap |
| **Brand Solid (Sky Blue)** | [`vistara_logo_coral.png`](../assets/branding/vistara_logo_coral.png) · [`.svg`](../assets/branding/vistara_logo_coral.svg) | Splash screen, banner promo, cover presentasi |
| **White Transparent** | [`vistara_logo_white.png`](../assets/branding/vistara_logo_white.png) · [`.svg`](../assets/branding/vistara_logo_white.svg) | Navbar transparan di atas foto hero & footer gelap |
| **Monochrome Dark** | [`vistara_logo_mono_dark.png`](../assets/branding/vistara_logo_mono_dark.png) · [`.svg`](../assets/branding/vistara_logo_mono_dark.svg) | Dokumen formal, cetak hitam-putih, watermark |
| **Wordmark + Tagline** | [`vistara_logo_tagline.png`](../assets/branding/vistara_logo_tagline.png) · [`.svg`](../assets/branding/vistara_logo_tagline.svg) | Halaman login, onboarding, cover proposal/slide |
| **App Icon Primary (`vi`)** | [`vistara_app_icon.png`](../assets/branding/vistara_app_icon.png) · [`.svg`](../assets/branding/vistara_app_icon.svg) | Launcher Android, favicon web, ikon PWA |
| **App Icon Light (`vi`)** | [`vistara_app_icon_light.png`](../assets/branding/vistara_app_icon_light.png) · [`.svg`](../assets/branding/vistara_app_icon_light.svg) | Badge kecil di AppBar, avatar di atas foto gelap |

### Aturan UI/UX Logo
- **Clear Space (Ruang Aman):** Beri jarak kosong minimal sebesar **25% tinggi emblem** di sekeliling logo agar tidak terasa sesak.
- **Ukuran Minimum:** App icon tetap terbaca jelas hingga `24 × 24 px` (favicon `16–32 px`); logo horizontal sebaiknya minimal lebar `120 px` agar tipografi tetap tajam.
- **Do's & Don'ts:**
  - **Gunakan** logo horizontal di latar putih/terang agar kontras wordmark tetap tinggi.
  - **Jangan** meregangkan (*stretch*), memutar, menambahkan drop shadow berat, atau mengganti warna emblem di luar palet resmi Vistara.

---

## 3. Palet Warna (Travel Sky Blue & Crisp Cloud)

Dipilih agar langsung terasa familier, segar, dan *trustworthy* layaknya aplikasi travel modern (seperti Traveloka/Agoda), sekaligus membiarkan foto destinasi alam tampil bersih di atas kanvas netral sejuk.

### Warna Utama & Aksen

| Peran | Nama | Hex | Penggunaan |
|---|---|---|---|
| **Primary** | Travel Sky Blue | `#0284C7` | Tombol utama (*Mulai Jelajah*, *Buat Reservasi*, *Masuk*), navigasi aktif, harga utama |
| **Primary Dark** | Deep Ocean Blue | `#0369A1` | State hover/pressed, teks di atas container biru muda |
| **Primary Gradient** | Royal Travel Blue | `#1D63ED` | Pasangan gradien logo & header Jelajah |
| **Primary Soft** | Soft Sky Tint | `#E0F2FE` | Container/badge aktif, highlight ringan |
| **Secondary / Accent** | Sunlit Amber | `#F59E0B` | Pin lokasi & rute pada logo, bookmark aktif, ikon populer, garis aksen |
| **Secondary Light** | Bright Sun Gold | `#FCD34D` | Highlight *italic* & label lokasi di atas permukaan gelap/biru |
| **Secondary Soft** | Warm Sun Tint | `#FEF3C7` | Container badge aksen hangat |

### Warna Netral (Crisp Cloud & Slate)

| Peran | Nama | Hex | Penggunaan |
|---|---|---|---|
| **Scaffold Background** | Crisp Cloud | `#F8FAFC` | Latar belakang utama halaman |
| **Surface / Card** | Pure White | `#FFFFFF` | Kartu destinasi, bottom sheet, dialog, AppBar |
| **Surface Subtle** | Slate 100 | `#F1F5F9` | Isi input field, chip non-aktif, placeholder gambar |
| **Border / Divider** | Slate 200 | `#E2E8F0` | Garis tepi kartu, divider, border input |
| **Text Primary** | Deep Slate Ink | `#0F172A` | Judul, teks utama, angka harga/kuota |
| **Text Secondary** | Slate 600 | `#475569` | Deskripsi, lokasi, metadata |
| **Text Muted** | Slate 400 | `#94A3B8` | Placeholder input, caption, timestamp |
| **Dark Canvas** | Midnight Ocean | `#0B1324` | Footer gelap & latar fallback sinematik |

### Warna Semantik (Status Reservasi & Feedback)

| Status | Warna Utama | Background Badge | Teks Badge | Contoh Penggunaan |
|---|---|---|---|---|
| **Success** | `#10B981` | `#DCFCE7` | `#065F46` | Reservasi dikonfirmasi, aksi berhasil |
| **Warning** | `#F59E0B` | `#FEF3C7` | `#92400E` | Menunggu konfirmasi (*pending*) |
| **Error** | `#DC2626` | `#FEE2E2` | `#991B1B` | Dibatalkan, ditolak, error validasi/API |
| **Info** | `#4F46E5` | `#EEF2FF` | `#3730A3` | Selesai (*completed*), informasi sistem |

---

## 4. Tipografi Editorial

Gunakan pairing editorial majalah perjalanan: **Instrument Serif** (*display & italic headline* yang berkarakter hangat) dipadukan dengan **Plus Jakarta Sans** (*UI, navigasi, harga, & deskripsi*).

| Level | Font & Ukuran | Weight | Penggunaan |
|---|---|---|---|
| **Display Hero** | Instrument Serif `74 sp` (Desktop) / `44 sp` (Mobile) | Regular (`400`) + *Italic* | Headline sinematik *full-bleed* Landing Page |
| **Display Section** | Instrument Serif `44 sp` (Desktop) / `30 sp` (Mobile) | Regular (`400`) + *Italic* | Judul bab editorial & blok *signature* Terracotta |
| **Headline Large** | Plus Jakarta Sans `28 sp` | Bold (`700`) | Judul utama halaman login / katalog |
| **Headline Medium** | Plus Jakarta Sans `22 sp` | Bold (`700`) | Judul halaman & nama destinasi di detail |
| **Title Large** | Plus Jakarta Sans `18 sp` | SemiBold (`600`) | Judul AppBar, judul sub-section |
| **Title Medium** | Plus Jakarta Sans `15–16 sp` | SemiBold (`600`) | Nama destinasi pada kartu |
| **Body Large** | Plus Jakarta Sans `15–16 sp` | Regular (`400`) | Deskripsi utama, narasi editorial |
| **Body Medium** | Plus Jakarta Sans `14 sp` | Regular (`400`) | Lokasi, metadata, detail reservasi |
| **Label Large** | Plus Jakarta Sans `14 sp` | SemiBold (`600`) | Teks tombol aksi |
| **Label Small** | Plus Jakarta Sans `12 sp` | Medium (`500`) | Label bab, status, caption |

---

## 5. Layout, Spacing, & Radius Konsisten (`AppSpacing` & `AppRadius`)

- **Grid & Spacing (`AppSpacing`):** Gunakan skala kelipatan `4 px` (`xs: 4`, `sm: 8`, `md: 12`, `lg: 16`, `xl: 24`, `xxl: 32`, `xxxl: 48`).
- **Jarak Antar Section:** `96 px` di desktop, `64 px` di mobile (`AppSpacing.sectionY`).
- **Margin Halaman & Lebar Maksimum:** `40 px` di desktop, `20 px` di mobile (`AppSpacing.pageX`), dengan batas konten `1200 px` (`AppSpacing.maxContentWidth`).
- **Border Radius (`AppRadius` — 4 Tier Konsisten):**
  - `sm (12 px)`: Input form, kontrol dalam kartu, kotak *stepper*.
  - `md (16 px)`: Foto editorial (*Story Spread*), *inner glass dock* pada kartu poster.
  - `lg (22 px)`: Kartu destinasi utama (`PosterDestinationCard`), *Vistara Boarding Pass*.
  - `pill (999 px)`: Tombol aksi, *search bar*, chip, & badge status.
- **Elevation & Permukaan:** Gunakan kanvas hangat **Warm Paper (`#FAF7F2`)** dan permukaan **Warm Sand (`#F2ECE3`)** dengan *ambient shadow* lembut yang konsisten.

---

## 6. Prinsip UI/UX Vistara

1. **Photo-First untuk Destinasi:** Foto destinasi menjadi fokus utama kartu (rasio `16:10` atau `4:3`, sudut membulat halus, dengan placeholder loading & fallback ikon jika gambar gagal dimuat).
2. **Satu Aksi Utama per Layar:** Gunakan **Terracotta Coral** (`FilledButton`) untuk aksi utama seperti *Masuk* atau *Buat Reservasi* agar langsung mencolok di antara foto alam.
3. **Feedback Jelas di Setiap State:** Setiap halaman yang memuat API wajib menangani 4 kondisi: *loading*, *data tersedia*, *kosong (empty state)*, dan *error (dengan tombol Coba lagi)*.
4. **Responsif Web & Android:** Batasi lebar maksimum konten form/feed (`maxWidth: 480` untuk form, `maxWidth: 960` untuk katalog) agar nyaman dilihat baik di HP Android maupun di browser desktop.

---

## 7. Tone of Voice (Copywriting)

Gunakan bahasa Indonesia yang **ramah, ringkas, dan langsung ke aksi**:

- **Tombol aksi:** `Masuk`, `Buat Reservasi`, `Simpan Perubahan`, `Coba Lagi`.
- **Empty state:** `"Belum ada reservasi. Yuk, pilih destinasi favoritmu!"`
- **Error state:** `"Gagal memuat destinasi. Periksa koneksi lalu coba lagi."`

---

## 8. Implementasi di Kode

Semua token warna, tipografi, dan komponen tema diatur terpusat di [`lib/app/theme/app_theme.dart`](../lib/app/theme/app_theme.dart). Hindari menulis hex warna secara *hardcode* langsung di dalam widget; gunakan `Theme.of(context).colorScheme`, `Theme.of(context).textTheme`, atau konstanta `AppColors`.
