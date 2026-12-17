import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../destinations/domain/destination.dart';
import '../../../reservations/domain/reservation.dart';
import '../../../reservations/presentation/widgets/reservation_status_badge.dart';

/// 1. Interactive Tabbed Product Showcase (Mindtrip-inspired, soft & borderless).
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
          'Bandingkan lokasi, deskripsi lengkap, dan harga tiket masuk secara transparan sebelum menentukan tujuan perjalananmu.',
      icon: Icons.explore_outlined,
    ),
    (
      label: 'Reservasi Cepat',
      title: 'Atur tanggal dan rombongan dalam detik.',
      body:
          'Pilih jadwal kunjungan masa depan dan jumlah pengunjung (1–100 orang) dengan estimasi total biaya yang langsung terhitung otomatis.',
      icon: Icons.calendar_month_outlined,
    ),
    (
      label: 'Pantau Status',
      title: 'Semua tiket dan status rapi di satu tempat.',
      body:
          'Lacak status reservasimu dari Menunggu, Dikonfirmasi, hingga Selesai tanpa perlu mencari bukti chat atau catatan terpisah.',
      icon: Icons.confirmation_number_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final current = _tabs[_selectedTab];

    return Column(
      children: [
        const Text('SATU TEMPAT UNTUK SEMUA', style: AppTypography.eyebrow),
        const SizedBox(height: 10),
        Text(
          'Semua kebutuhan kunjungan\ndalam satu aplikasi.',
          textAlign: TextAlign.center,
          style: AppTypography.displaySection(isDesktop: widget.isDesktop),
        ),
        const SizedBox(height: 24),
        // Soft Pill Tab Selector
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: List.generate(_tabs.length, (i) {
            final tab = _tabs[i];
            final active = i == _selectedTab;
            return Material(
              color: active ? AppColors.textPrimary : AppColors.surfaceSubtle,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: InkWell(
                onTap: () => setState(() => _selectedTab = i),
                borderRadius: BorderRadius.circular(AppRadius.pill),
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
        // Soft Surface Showcase Container (tanpa kotak bertumpuk)
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(widget.isDesktop ? 40 : 22),
          decoration: BoxDecoration(
            color: AppColors.surfaceSubtle,
            borderRadius: BorderRadius.circular(AppRadius.container),
          ),
          child: widget.isDesktop
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      flex: 5,
                      child: _ShowcaseCopy(
                        title: current.title,
                        body: current.body,
                        onExplore: widget.onExplore,
                      ),
                    ),
                    const SizedBox(width: 40),
                    Expanded(
                      flex: 6,
                      child: _ShowcasePreviewPanel(
                        tabIndex: _selectedTab,
                        destination: widget.featured,
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ShowcasePreviewPanel(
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
            height: 1.58,
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: onExplore,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.textPrimary,
            foregroundColor: Colors.white,
          ),
          icon: const Icon(Icons.arrow_forward_rounded, size: 17),
          iconAlignment: IconAlignment.end,
          label: const Text('Mulai Jelajah'),
        ),
      ],
    );
  }
}

class _ShowcasePreviewPanel extends StatelessWidget {
  const _ShowcasePreviewPanel({
    required this.tabIndex,
    required this.destination,
  });

  final int tabIndex;
  final Destination destination;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 240),
      child: switch (tabIndex) {
        0 => Column(
          key: const ValueKey(0),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.photo),
              child: AspectRatio(
                aspectRatio: 16 / 10,
                child: destination.imageUrl != null
                    ? CachedNetworkImage(
                        imageUrl: destination.imageUrl!,
                        fit: BoxFit.cover,
                        placeholder: (_, __) =>
                            Container(color: AppColors.border),
                        errorWidget: (_, __, ___) => Container(
                          color: AppColors.border,
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.landscape_outlined,
                            size: 32,
                            color: AppColors.textMuted,
                          ),
                        ),
                      )
                    : Container(color: AppColors.border),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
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
                      const SizedBox(height: 2),
                      Text(destination.location, style: textTheme.bodyMedium),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${formatRupiah(destination.price)} / orang',
                  style: textTheme.titleMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
        1 => Container(
          key: const ValueKey(1),
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Ringkasan Reservasi', style: textTheme.titleMedium),
              const SizedBox(height: 16),
              _PreviewRow(label: 'Destinasi', value: destination.name),
              const Divider(height: 22),
              const _PreviewRow(
                label: 'Tanggal Kunjungan',
                value: '24 Des 2026, 09:00',
              ),
              const Divider(height: 22),
              const _PreviewRow(label: 'Jumlah Pengunjung', value: '3 orang'),
              const Divider(height: 22),
              _PreviewRow(
                label: 'Estimasi Total',
                value: formatRupiah(destination.price * 3),
                highlight: true,
              ),
            ],
          ),
        ),
        _ => Container(
          key: const ValueKey(2),
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          child: Column(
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
              const SizedBox(height: 16),
              Text(
                destination.name,
                style: textTheme.titleLarge,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(destination.location, style: textTheme.bodyMedium),
              const Divider(height: 26),
              const _PreviewRow(
                label: 'Jadwal',
                value: '24 Des 2026 · 3 orang',
              ),
              const SizedBox(height: 8),
              _PreviewRow(
                label: 'Total Tiket',
                value: formatRupiah(destination.price * 3),
                highlight: true,
              ),
            ],
          ),
        ),
      },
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
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: highlight ? 15.5 : 14,
              fontWeight: highlight ? FontWeight.w700 : FontWeight.w600,
              color: highlight ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

/// 2. Cara Kerja Singkat — 3 langkah editorial borderless sesuai alur API Vistara.
class HowItWorksSection extends StatelessWidget {
  const HowItWorksSection({required this.isDesktop, super.key});

  final bool isDesktop;

  static const _steps = [
    (
      number: '01',
      title: 'Jelajah destinasi pilihan',
      description:
          'Cari berdasarkan nama atau wilayah, lihat foto asli dari pengelola, dan cek harga tiket secara transparan.',
    ),
    (
      number: '02',
      title: 'Atur jadwal & rombongan',
      description:
          'Tentukan tanggal kunjungan mendatang dan jumlah pengunjung (1–100 orang) dengan estimasi biaya otomatis.',
    ),
    (
      number: '03',
      title: 'Pantau status reservasi',
      description:
          'Semua riwayat dan status konfirmasi tersimpan rapi di akunmu, siap ditunjukkan saat tiba di lokasi.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('CARA KERJA', style: AppTypography.eyebrow),
        const SizedBox(height: 8),
        Text(
          'Dari ide perjalanan ke tiket kunjungan\ndalam tiga langkah.',
          style: AppTypography.displaySection(isDesktop: isDesktop),
        ),
        const SizedBox(height: 32),
        if (isDesktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < _steps.length; i++) ...[
                if (i > 0) const SizedBox(width: 28),
                Expanded(
                  child: _EditorialStepItem(
                    number: _steps[i].number,
                    title: _steps[i].title,
                    description: _steps[i].description,
                  ),
                ),
              ],
            ],
          )
        else
          Column(
            children: [
              for (var i = 0; i < _steps.length; i++) ...[
                if (i > 0) const SizedBox(height: 24),
                _EditorialStepItem(
                  number: _steps[i].number,
                  title: _steps[i].title,
                  description: _steps[i].description,
                ),
              ],
            ],
          ),
      ],
    );
  }
}

class _EditorialStepItem extends StatelessWidget {
  const _EditorialStepItem({
    required this.number,
    required this.title,
    required this.description,
  });

  final String number;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.only(top: 18),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            number,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: textTheme.bodyMedium?.copyWith(height: 1.55),
          ),
        ],
      ),
    );
  }
}

/// 3. Minimalist Multi-Column Footer.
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
