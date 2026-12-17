---
name: ui-ux-design-workflow
description: >-
  Structured end-to-end UI/UX design workflow covering discovery, ATM visual
  benchmarking, brand & design tokens, information architecture, high-fidelity
  implementation, and UX verification. Use this skill whenever the user asks to
  design or redesign an app/website UI, build a brand system, create a landing
  page, or follow a step-by-step UI/UX design process.
---

# UI/UX Design Workflow

Gunakan workflow berurutan ini untuk merancang UI/UX produk (mobile maupun web) agar hasilnya modern, kohesif, berkarakter, dan terhindar dari tampilan generik ("AI slop").

> **Aturan Emas:** Jangan langsung menulis kode halaman sebelum **Step 1–3** (konteks, referensi ATM, dan design tokens) disepakati bersama user.

---

## Step 1 — Product & UX Discovery

Pahami konteks produk sebelum menyentuh visual:

1. Identifikasi **tujuan utama produk**, **role pengguna** (misal User vs Admin), dan **2–3 alur inti** (*core user journeys*).
2. Tentukan jenis konten dominan:
   - *Photo-first* (wisata, kuliner, properti) → fotografi adalah pusat perhatian.
   - *Action/Data-first* (keuangan, dashboard, produktivitas) → tipografi, angka, dan kecepatan aksi adalah pusat perhatian.
3. Periksa dokumen kontrak data/API (misal `docs/API.md`) agar desain tidak menampilkan data atau fitur fiktif yang tidak didukung sistem.

**Output Step 1:** Ringkasan 3–5 poin tentang target user, alur utama, dan prioritas konten.

---

## Step 2 — Visual Direction & ATM Benchmarking

Kunci arah visual berbasis referensi produk nyata, bukan tebakan:

1. Tawarkan atau minta **1–3 referensi aplikasi/website modern yang relevan** (misal dari Mobbin, 60fps.design, Godly, atau aplikasi rilis nyata).
2. Terapkan metode **ATM (Amati – Tiru – Modifikasi)**:
   - **Amati:** Hierarki visual, penggunaan *whitespace*, struktur navigasi, dan ritme section.
   - **Tiru:** Pola layout & interaksi yang sudah terbukti nyaman di mata user.
   - **Modifikasi:** Sesuaikan warna, tipografi, copywriting, dan fitur agar 100% mencerminkan identitas produk sendiri.
3. Minta persetujuan user atas 1 arah visual sebelum lanjut.

**Output Step 2:** 1 referensi utama + catatan singkat ATM (apa yang diamati, ditiru, dan dimodifikasi).

---

## Step 3 — Brand Identity & Design Tokens

Bangun fondasi visual yang konsisten sebelum membuat halaman:

1. **Identitas & Logo:**
   - Rumuskan nama, tagline, serta filosofi singkat logo/wordmark.
   - Pastikan aset logo untuk UI memiliki **latar transparan (`Alpha = 0`)** dan *padding* rapi agar tidak memunculkan kotak putih di header.
   - Siapkan varian esensial: *Primary Light*, *Dark/White Surface*, *Monochrome*, dan *App Icon 1:1*.
2. **Aturan Warna 90–10:**
   - **~90% Netral Bersih:** Kanvas (`#FFFFFF` / `#FAFAF9`), teks utama (`#111111`), teks sekunder (`#71717A`), border tipis (`#E4E4E7`), permukaan halus (`#F4F4F5`).
   - **~10% Warna Brand (*Primary Accent*):** Hanya untuk logo, CTA utama, dan indikator aktif—jangan disebar merata ke seluruh elemen.
   - **Warna Semantik Terpisah:** `success`, `warning`, `error`, `info` tidak boleh bentrok dengan warna brand.
3. **Dokumentasi & Implementasi Token:**
   - Catat pedoman di `docs/BRANDING.md`.
   - Terapkan langsung ke file tema pusat (misal `lib/app/theme/app_theme.dart` atau CSS variables).

**Output Step 3:** `docs/BRANDING.md`, aset logo/icon transparan, dan file tema pusat.

---

## Step 4 — Information Architecture & User Flow

Susun kerangka layar dan navigasi sebelum implementasi detail:

1. Petakan **daftar halaman** dan **pola navigasi adaptif** (misal: *Sticky Top Navbar* untuk layar lebar/desktop, *Bottom Navigation Bar* ringkas untuk mobile).
2. Tentukan hierarki informasi tiap halaman (*above the fold* harus langsung menampilkan nilai utama produk).
3. Rancang **4 state wajib** untuk setiap layar yang memuat data:
   - *Loading*, *Data tersedia*, *Empty state* (dengan tombol aksi ramah), dan *Error state* (dengan tombol *Coba lagi*).

**Output Step 4:** Peta route/halaman dan daftar section per layar.

---

## Step 5 — High-Fidelity UI Implementation

Bangun UI menggunakan komponen modular dan token tema:

1. Selalu baca dan patuhi [Anti-AI-Slop Checklist](./references/anti-ai-slop-checklist.md) sebelum menulis widget/komponen.
2. Gunakan token dari file tema (`Theme.of(context)`, `AppColors`, variabel CSS)—hindari *hardcode* warna acak di dalam widget.
3. Pastikan layout responsif untuk layar **mobile** maupun **desktop/browser** (`ConstrainedBox`, `LayoutBuilder`, breakpoint jelas).

**Output Step 5:** Halaman UI siap dijalankan dengan komponen modular yang bersih.

---

## Step 6 — Visual & UX Verification

Validasi hasil sebelum menyerahkan ke user:

1. Jalankan test otomatis / static analysis (`flutter test`, `flutter analyze`, atau build check) untuk memastikan **nol error kompilasi** dan **nol layout overflow**.
2. Jika menghasilkan aset gambar/logo baru, periksa visualnya langsung (termasuk cek transparansi dan proporsi).
3. Minta feedback spesifik dari user (bagian mana yang sudah pas dan mana yang masih terasa kurang) untuk iterasi cepat.

**Output Step 6:** Bukti verifikasi lulus + ringkasan perubahan yang siap ditinjau user.
