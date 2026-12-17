# Anti-AI-Slop UI/UX Checklist

Periksa daftar ini sebelum menyelesaikan implementasi UI agar desain terasa modern, matang, dan dibuat oleh product designer sungguhan (bukan template generik):

## 1. Disiplin Warna (Aturan 90–10)
- [ ] **Hindari banjir warna brand:** Jangan mewarnai header, icon search, semua chip, border kartu, dan tombol panah sekaligus dengan warna *primary*.
- [ ] **Hindari gradien pastel generik** (misal header peach/ungu/biru muda pudar) jika kanvas putih/gelap bersih justru membuat foto dan tipografi lebih menonjol.
- [ ] **Kontras teks tegas:** Gunakan tinta gelap bersih (`#111111` / `#18181B`) untuk judul dan abu netral (`#71717A`) untuk metadata—hindari teks abu terlalu pucat.

## 2. Kartu & Komposisi Layout
- [ ] **Hindari "kotak di dalam kotak":** Untuk konten *photo-first*, pertimbangkan kartu *borderless* (foto rounded langsung diikuti tipografi bersih di kanvas) alih-alih kartu ber-border + drop shadow berat + divider internal.
- [ ] **Jangan menumpuk badge di atas foto:** Maksimal 1 elemen utilitas halus di sudut foto (misal tombol simpan/bookmark). Hindari menempelkan 2–3 badge warna-warni sekaligus di atas gambar.
- [ ] **Beri ruang bernapas (*whitespace*):** Jarak antar section minimal `48–80 px` di desktop (`32–48 px` di mobile) agar mata tidak lelah.

## 3. Tipografi & Micro-Copy
- [ ] **Tight letter-spacing untuk headline besar** (`-0.8` s.d. `-2.0`) agar judul besar terlihat tajam dan editorial.
- [ ] **Hierarki 3 tingkat jelas:** Judul utama → Metadata/lokasi → Harga/aksi.
- [ ] **Bahasa natural & berorientasi aksi:** Gunakan teks tombol yang jelas (`Mulai Jelajah`, `Buat Reservasi`, `Coba Lagi`), hindari label kaku/teknis (`Submit`, `Mode Preview`).

## 4. Aset & Detail Teknis
- [ ] **Logo transparan:** Pastikan logo di navbar/header memakai PNG/SVG transparan tanpa kotak latar yang kontras dengan warna header.
- [ ] **Responsif nyata:** Uji di lebar mobile (`< 680 px`) dan desktop (`>= 820 px`) tanpa *horizontal overflow*.
- [ ] **Navigasi adaptif:** Gunakan Top Navbar di layar lebar dan Bottom Bar ringkas di mobile agar pengalaman terasa native di kedua perangkat.
