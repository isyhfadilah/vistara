import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../destinations/domain/destination.dart';
import '../../../reservations/domain/reservation.dart';
import '../../../reservations/presentation/widgets/reservation_status_badge.dart';

/// 1. Interactive Tabbed Product Showcase ("One place for every trip")
class InteractiveShowcaseSection extends StatefulWidget {
  const InteractiveShowcaseSection({
    required this.featured,
    required this.isDesktop,
    required this.onExplore,
    super.key,
  });

  final Destination featured;
  final bool isDesktop;
  final VoidCallback onExplore;

  @override
  State<InteractiveShowcaseSection> createState() =>
      _InteractiveShowcaseSectionState();
}

class _InteractiveShowcaseSectionState
    extends State<InteractiveShowcaseSection> {
  int _selectedTab = 0;

  static const _tabs = [
    (
      label: 'Katalog Visual',
      title: 'Jelajahi destinasi lewat foto yang hidup.',
      body:
          'Bandingkan lokasi, deskripsi lengkap, dan harga tiket masuk secara transparan sebelum memutuskan tujuan perjalananmu.',
      icon: Icons.explore_outlined,
    ),
    (
      label: 'Reservasi Cepat',
      title: 'Atur tanggal dan jumlah pengunjung dalam detik.',
      body:
          'Pilih jadwal kunjungan masa depan dan jumlah rombongan (1–100 orang) dengan estimasi total biaya yang langsung terhitung otomatis.',
      icon: Icons.calendar_month_outlined,
    ),
    (
      label: 'Pantau Status',
      title: 'Semua tiket & status kunjungan rapi di satu tempat.',
      body:
          'Lacak status reservasimu dari Menunggu, Dikonfirmasi, hingga Selesai tanpa perlu mencari bukti chat atau catatan terpisah.',
      icon: Icons.confirmation_number_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final current = _tabs[_selectedTab];
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        Text(
          'SATU TEMPAT UNTUK SEMUA',
          style: textTheme.labelSmall?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Semua kebutuhan kunjungan\ndalam satu aplikasi.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: widget.isDesktop ? 36 : 26,
            fontWeight: FontWeight.w700,
            letterSpacing: -1.0,
            height: 1.12,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 24),
        // Interactive Tab Selector
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 10,
          children: List.generate(_tabs.length, (i) {
            final tab = _tabs[i];
            final active = i == _selectedTab;
            return Material(
              color: active ? AppColors.textPrimary : AppColors.surfaceSubtle,
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                onTap: () => setState(() => _selectedTab = i),
                borderRadius: BorderRadius.circular(999),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        tab.icon,
                        size: 16,
                        color: active ? Colors.white : AppColors.textPrimary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        tab.label,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: active ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 28),
        // Showcase Container
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(widget.isDesktop ? 36 : 22),
          decoration: BoxDecoration(
            color: AppColors.surfaceSubtle,
            borderRadius: BorderRadius.circular(28),
          ),
          child: widget.isDesktop
              ? Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: _ShowcaseCopy(
                        title: current.title,
                        body: current.body,
                        onExplore: widget.onExplore,
                      ),
                    ),
                    const SizedBox(width: 36),
                    Expanded(
                      flex: 6,
                      child: _ShowcasePreviewCard(
                        tabIndex: _selectedTab,
                        destination: widget.featured,
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ShowcasePreviewCard(
                      tabIndex: _selectedTab,
                      destination: widget.featured,
                    ),
                    const SizedBox(height: 24),
                    _ShowcaseCopy(
                      title: current.title,
                      body: current.body,
                      onExplore: widget.onExplore,
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _ShowcaseCopy extends StatelessWidget {
  const _ShowcaseCopy({
    required this.title,
    required this.body,
    required this.onExplore,
  });

  final String title;
  final String body;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.7,
            height: 1.18,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          body,
          style: textTheme.bodyLarge?.copyWith(
            color: AppColors.textSecondary,
            height: 1.55,
          ),
        ),
        const SizedBox(height: 22),
        FilledButton.icon(
          onPressed: onExplore,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.textPrimary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          icon: const Icon(Icons.arrow_forward_rounded, size: 17),
          iconAlignment: IconAlignment.end,
          label: const Text('Coba Sekarang'),
        ),
      ],
    );
  }
}

class _ShowcasePreviewCard extends StatelessWidget {
  const _ShowcasePreviewCard({
    required this.tabIndex,
    required this.destination,
  });

  final int tabIndex;
  final Destination destination;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: Container(
        key: ValueKey(tabIndex),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: switch (tabIndex) {
          0 => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: destination.imageUrl != null
                        ? CachedNetworkImage(
                            imageUrl: destination.imageUrl!,
                            fit: BoxFit.cover,
                          )
                        : Container(color: AppColors.surfaceSubtle),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            destination.name,
                            style: textTheme.titleLarge,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            destination.location,
                            style: textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      formatRupiah(destination.price),
                      style: textTheme.titleMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          1 => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ringkasan Reservasi', style: textTheme.titleMedium),
                const SizedBox(height: 14),
                _PreviewRow(label: 'Destinasi', value: destination.name),
                const Divider(height: 20),
                const _PreviewRow(
                  label: 'Tanggal Kunjungan',
                  value: '24 Des 2026, 09:00',
                ),
                const Divider(height: 20),
                const _PreviewRow(label: 'Pengunjung', value: '3 orang'),
                const Divider(height: 20),
                _PreviewRow(
                  label: 'Estimasi Total',
                  value: formatRupiah(destination.price * 3),
                  highlight: true,
                ),
              ],
            ),
          _ => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Tiket Kunjungan', style: textTheme.titleMedium),
                    const ReservationStatusBadge(
                      status: ReservationStatus.confirmed,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(destination.name, style: textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        '${destination.location} · 2 orang',
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 10),
                      const Row(
                        children: [
                          Icon(
                            Icons.verified_outlined,
                            size: 16,
                            color: AppColors.success,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Siap dikunjungi sesuai jadwal',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.successText,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
        },
      ),
    );
  }
}

class _PreviewRow extends StatelessWidget {
  const _PreviewRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        Text(
          value,
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: highlight ? FontWeight.w700 : FontWeight.w600,
            color: highlight ? AppColors.primary : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

/// 2. Alternating Editorial Feature Split (Mindtrip "Tailored to you" / "Travel together")
class EditorialFeatureSplit extends StatelessWidget {
  const EditorialFeatureSplit({
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.highlights,
    required this.imageUrl,
    required this.isDesktop,
    this.reversed = false,
    super.key,
  });

  final String eyebrow;
  final String title;
  final String description;
  final List<String> highlights;
  final String imageUrl;
  final bool isDesktop;
  final bool reversed;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final copyBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: textTheme.labelSmall?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          title,
          style: TextStyle(
            fontSize: isDesktop ? 32 : 24,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.8,
            height: 1.15,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          description,
          style: textTheme.bodyLarge?.copyWith(
            color: AppColors.textSecondary,
            height: 1.55,
          ),
        ),
        const SizedBox(height: 18),
        for (final item in highlights) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.check_circle_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
        ],
      ],
    );

    final imageBlock = ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: CachedNetworkImage(
          imageUrl: imageUrl,
          fit: BoxFit.cover,
          placeholder: (_, __) => Container(color: AppColors.surfaceSubtle),
          errorWidget: (_, __, ___) =>
              Container(color: AppColors.surfaceSubtle),
        ),
      ),
    );

    if (!isDesktop) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          imageBlock,
          const SizedBox(height: 24),
          copyBlock,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: reversed
          ? [
              Expanded(flex: 5, child: copyBlock),
              const SizedBox(width: 48),
              Expanded(flex: 6, child: imageBlock),
            ]
          : [
              Expanded(flex: 6, child: imageBlock),
              const SizedBox(width: 48),
              Expanded(flex: 5, child: copyBlock),
            ],
    );
  }
}

/// 3. Testimonials / Social Proof Section
class TestimonialsSection extends StatelessWidget {
  const TestimonialsSection({required this.isDesktop, super.key});

  final bool isDesktop;

  static const _reviews = [
    (
      quote:
          'Tampilannya bersih banget. Cari spot wisata di Bandung terus langsung atur jadwal kunjungan nggak sampai 2 menit.',
      author: 'Nadia Putri',
      trip: 'Kawah Putih Ciwidey',
    ),
    (
      quote:
          'Enak banget semua riwayat reservasi dan status konfirmasinya ngumpul di satu halaman. Nggak perlu scroll chat lagi.',
      author: 'Raka Pratama',
      trip: 'Taman Nasional Bromo',
    ),
    (
      quote:
          'Foto destinasinya jelas, harganya transparan per orang, dan langsung tahu estimasi total buat rombongan keluarga.',
      author: 'Siti Rahma',
      trip: 'Desa Wisata Penglipuran',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        Text(
          'KATA PENJELAJAH',
          style: textTheme.labelSmall?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Dirancang agar perjalanan\nterasa lebih ringan.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: isDesktop ? 34 : 26,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.9,
            height: 1.15,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 28),
        if (isDesktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < _reviews.length; i++) ...[
                Expanded(child: _TestimonialCard(review: _reviews[i])),
                if (i < _reviews.length - 1) const SizedBox(width: 18),
              ],
            ],
          )
        else
          Column(
            children: [
              for (var i = 0; i < _reviews.length; i++) ...[
                _TestimonialCard(review: _reviews[i]),
                if (i < _reviews.length - 1) const SizedBox(height: 14),
              ],
            ],
          ),
      ],
    );
  }
}

class _TestimonialCard extends StatelessWidget {
  const _TestimonialCard({required this.review});

  final ({String quote, String author, String trip}) review;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.star_rounded, size: 17, color: AppColors.secondary),
              Icon(Icons.star_rounded, size: 17, color: AppColors.secondary),
              Icon(Icons.star_rounded, size: 17, color: AppColors.secondary),
              Icon(Icons.star_rounded, size: 17, color: AppColors.secondary),
              Icon(Icons.star_rounded, size: 17, color: AppColors.secondary),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            '"${review.quote}"',
            style: textTheme.bodyLarge?.copyWith(height: 1.55),
          ),
          const SizedBox(height: 18),
          Text(
            review.author,
            style: textTheme.titleMedium,
          ),
          Text(
            review.trip,
            style: textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}

/// 4. Interactive FAQ Accordion Section
class LandingFaqSection extends StatefulWidget {
  const LandingFaqSection({required this.isDesktop, super.key});

  final bool isDesktop;

  @override
  State<LandingFaqSection> createState() => _LandingFaqSectionState();
}

class _LandingFaqSectionState extends State<LandingFaqSection> {
  int? _openIndex = 0;

  static const _faqs = [
    (
      q: 'Apakah Vistara gratis digunakan?',
      a: 'Ya, menjelajah katalog destinasi, menyimpan tempat favorit, dan membuat reservasi kunjungan di Vistara dapat digunakan secara gratis.',
    ),
    (
      q: 'Bagaimana cara membuat reservasi kunjungan?',
      a: 'Pilih destinasi yang kamu inginkan, ketuk "Buat Reservasi", tentukan tanggal kunjungan mendatang dan jumlah pengunjung (1–100 orang), lalu konfirmasi.',
    ),
    (
      q: 'Bagaimana cara memantau status reservasi saya?',
      a: 'Buka menu "Reservasi Saya". Setiap reservasi akan menampilkan status terbaru (Menunggu, Dikonfirmasi, Selesai, atau Dibatalkan) secara real-time.',
    ),
    (
      q: 'Siapa yang mengelola daftar destinasi di Vistara?',
      a: 'Pengelola (Admin) dapat menambahkan destinasi baru beserta foto, memperbarui informasi harga/deskripsi, serta memverifikasi status reservasi masuk.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 760),
      child: Column(
        children: [
          Text(
            'FAQ',
            style: textTheme.labelSmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Pertanyaan yang sering ditanyakan',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: widget.isDesktop ? 34 : 26,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.9,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 28),
          for (var i = 0; i < _faqs.length; i++) ...[
            Container(
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: InkWell(
                onTap: () {
                  setState(() => _openIndex = _openIndex == i ? null : i);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _faqs[i].q,
                              style: textTheme.titleMedium?.copyWith(
                                fontSize: 16,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Icon(
                            _openIndex == i
                                ? Icons.remove_rounded
                                : Icons.add_rounded,
                            size: 20,
                            color: AppColors.textPrimary,
                          ),
                        ],
                      ),
                      if (_openIndex == i) ...[
                        const SizedBox(height: 10),
                        Text(
                          _faqs[i].a,
                          style: textTheme.bodyMedium?.copyWith(
                            fontSize: 14.5,
                            height: 1.55,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 5. Multi-Column Minimalist Footer (Mindtrip-style)
class LandingFooter extends StatelessWidget {
  const LandingFooter({
    required this.isDesktop,
    required this.onExplore,
    required this.onReservations,
    required this.onLogin,
    super.key,
  });

  final bool isDesktop;
  final VoidCallback onExplore;
  final VoidCallback onReservations;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(0, 44, 0, 36),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.asset(
                        'assets/branding/vistara_logo.png',
                        height: 26,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Jelajah destinasi, atur kunjunganmu.\nAplikasi katalog wisata & reservasi Nusantara.',
                        style: textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                _FooterColumn(
                  title: 'Produk',
                  links: [
                    ('Jelajah Destinasi', onExplore),
                    ('Reservasi Saya', onReservations),
                    ('Masuk Akun', onLogin),
                  ],
                ),
                const SizedBox(width: 56),
                _FooterColumn(
                  title: 'Proyek',
                  links: [
                    ('Kelompok 4 · Mobile Community', onExplore),
                    ('Flutter Web & Android', onExplore),
                  ],
                ),
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(
                  'assets/branding/vistara_logo.png',
                  height: 26,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 10),
                Text(
                  'Jelajah destinasi, atur kunjunganmu.',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    TextButton(
                      onPressed: onExplore,
                      child: const Text('Jelajah'),
                    ),
                    TextButton(
                      onPressed: onReservations,
                      child: const Text('Reservasi'),
                    ),
                    TextButton(
                      onPressed: onLogin,
                      child: const Text('Masuk'),
                    ),
                  ],
                ),
              ],
            ),
          const SizedBox(height: 32),
          const Divider(),
          const SizedBox(height: 20),
          Text(
            '© 2026 Vistara · Mobile Community Solution (Kelompok 4)',
            style: textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}

class _FooterColumn extends StatelessWidget {
  const _FooterColumn({
    required this.title,
    required this.links,
  });

  final String title;
  final List<(String, VoidCallback)> links;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        for (final (label, onTap) in links) ...[
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
