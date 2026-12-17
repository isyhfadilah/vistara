import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../destinations/domain/destination.dart';

/// 1. Interactive Mood-Filtered Bento Discovery Grid.
/// Pengunjung langsung bisa memilih suasana (Semua / Gunung / Pantai / Budaya),
/// menyimpan favorit, dan menjelajahi destinasi tanpa harus pindah halaman dulu.
class BentoDiscoverySection extends StatefulWidget {
  const BentoDiscoverySection({
    required this.destinations,
    required this.savedIds,
    required this.isDesktop,
    required this.onOpenDestination,
    required this.onToggleSave,
    required this.onViewAll,
    super.key,
  });

  final List<Destination> destinations;
  final Set<String> savedIds;
  final bool isDesktop;
  final ValueChanged<Destination> onOpenDestination;
  final ValueChanged<String> onToggleSave;
  final VoidCallback onViewAll;

  @override
  State<BentoDiscoverySection> createState() => _BentoDiscoverySectionState();
}

class _BentoDiscoverySectionState extends State<BentoDiscoverySection> {
  String _selectedMood = 'Semua';

  static const _moods = <({String key, String label, IconData icon})>[
    (key: 'Semua', label: 'Semua', icon: Icons.auto_awesome_outlined),
    (key: 'Gunung', label: 'Gunung & Kawah', icon: Icons.terrain_outlined),
    (key: 'Pantai', label: 'Pantai & Pulau', icon: Icons.waves_rounded),
    (key: 'Budaya', label: 'Desa & Budaya', icon: Icons.temple_hindu_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = _selectedMood == 'Semua'
        ? widget.destinations
        : widget.destinations
              .where((d) => d.category == _selectedMood)
              .toList();
    final visible = filtered.take(4).toList();
    final isDesktop = widget.isDesktop;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header + View All
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('EKSPLORASI CEPAT', style: AppTypography.eyebrow),
                  const SizedBox(height: 6),
                  Text(
                    'Mau suasana seperti apa?',
                    style: AppTypography.displaySection(isDesktop: isDesktop),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            TextButton(
              onPressed: widget.onViewAll,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
              ),
              child: const Text('Lihat Semua →'),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Interactive Mood Filter Pills
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final mood in _moods) ...[
                _MoodFilterPill(
                  label: mood.label,
                  icon: mood.icon,
                  selected: _selectedMood == mood.key,
                  onTap: () => setState(() => _selectedMood = mood.key),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 22),

        // Asymmetric Editorial Bento Grid
        if (visible.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            decoration: BoxDecoration(
              color: AppColors.surfaceSubtle,
              borderRadius: BorderRadius.circular(AppRadius.card),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.explore_off_outlined,
                  size: 32,
                  color: AppColors.textMuted,
                ),
                const SizedBox(height: 10),
                Text(
                  'Belum ada destinasi untuk kategori ini.',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => setState(() => _selectedMood = 'Semua'),
                  child: const Text('Tampilkan Semua'),
                ),
              ],
            ),
          )
        else if (isDesktop && visible.length >= 3)
          Column(
            children: [
              SizedBox(
                height: 430,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Left Hero Bento Tile (dominant)
                    Expanded(
                      flex: 6,
                      child: _BentoPhotoCard(
                        destination: visible[0],
                        isSaved: widget.savedIds.contains(visible[0].id),
                        large: true,
                        onTap: () => widget.onOpenDestination(visible[0]),
                        onToggleSave: () => widget.onToggleSave(visible[0].id),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Right Stacked Pair
                    Expanded(
                      flex: 5,
                      child: Column(
                        children: [
                          Expanded(
                            child: _BentoPhotoCard(
                              destination: visible[1],
                              isSaved: widget.savedIds.contains(visible[1].id),
                              onTap: () => widget.onOpenDestination(visible[1]),
                              onToggleSave: () =>
                                  widget.onToggleSave(visible[1].id),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Expanded(
                            child: _BentoPhotoCard(
                              destination: visible[2],
                              isSaved: widget.savedIds.contains(visible[2].id),
                              onTap: () => widget.onOpenDestination(visible[2]),
                              onToggleSave: () =>
                                  widget.onToggleSave(visible[2].id),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (visible.length >= 4) ...[
                const SizedBox(height: 16),
                SizedBox(
                  height: 220,
                  child: _BentoPhotoCard(
                    destination: visible[3],
                    isSaved: widget.savedIds.contains(visible[3].id),
                    wideBanner: true,
                    onTap: () => widget.onOpenDestination(visible[3]),
                    onToggleSave: () => widget.onToggleSave(visible[3].id),
                  ),
                ),
              ],
            ],
          )
        else
          // Mobile / Filtered Compact Grid
          Column(
            children: [
              for (var i = 0; i < visible.length; i++) ...[
                if (i > 0) const SizedBox(height: 14),
                SizedBox(
                  height: i == 0 ? 270 : 210,
                  child: _BentoPhotoCard(
                    destination: visible[i],
                    isSaved: widget.savedIds.contains(visible[i].id),
                    large: i == 0,
                    onTap: () => widget.onOpenDestination(visible[i]),
                    onToggleSave: () => widget.onToggleSave(visible[i].id),
                  ),
                ),
              ],
            ],
          ),
      ],
    );
  }
}

class _MoodFilterPill extends StatelessWidget {
  const _MoodFilterPill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.textPrimary : AppColors.surfaceSubtle,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? Colors.white : AppColors.textPrimary,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BentoPhotoCard extends StatelessWidget {
  const _BentoPhotoCard({
    required this.destination,
    required this.isSaved,
    required this.onTap,
    required this.onToggleSave,
    this.large = false,
    this.wideBanner = false,
  });

  final Destination destination;
  final bool isSaved;
  final VoidCallback onTap;
  final VoidCallback onToggleSave;
  final bool large;
  final bool wideBanner;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.photo),
      child: Material(
        color: const Color(0xFF18181B),
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (destination.imageUrl != null)
                CachedNetworkImage(
                  imageUrl: destination.imageUrl!,
                  fit: BoxFit.cover,
                  placeholder: (_, _) =>
                      Container(color: AppColors.surfaceSubtle),
                  errorWidget: (_, _, _) =>
                      Container(color: AppColors.surfaceSubtle),
                ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.35, 1.0],
                    colors: [Colors.transparent, Color(0xD9111111)],
                  ),
                ),
              ),
              // Single clean utility bookmark button (top-right)
              Positioned(
                top: 14,
                right: 14,
                child: Material(
                  color: Colors.white.withValues(alpha: 0.92),
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onToggleSave,
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: Icon(
                        isSaved
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        size: 18,
                        color: isSaved
                            ? AppColors.primary
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              // Clean Editorial Bottom Caption
              Positioned(
                left: 20,
                right: 20,
                bottom: 18,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${destination.category.toUpperCase()} · ${destination.location}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.8,
                              color: Colors.white.withValues(alpha: 0.80),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            destination.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: large ? 24 : 18.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.5,
                            ),
                          ),
                          if (large || wideBanner) ...[
                            const SizedBox(height: 4),
                            Text(
                              destination.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.78),
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          formatRupiah(destination.price),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '/ orang',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.72),
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 2. Interactive Trip Estimator ("Hitung Estimasi Kunjunganmu").
/// Mengajak pengunjung mencoba langsung simulasi harga & rombongan,
/// lalu langsung klik ke form reservasi destinasi pilihan mereka.
class InteractiveTripEstimatorSection extends StatefulWidget {
  const InteractiveTripEstimatorSection({
    required this.destinations,
    required this.isDesktop,
    required this.onReserve,
    required this.onOpenDetail,
    super.key,
  });

  final List<Destination> destinations;
  final bool isDesktop;
  final ValueChanged<Destination> onReserve;
  final ValueChanged<Destination> onOpenDetail;

  @override
  State<InteractiveTripEstimatorSection> createState() =>
      _InteractiveTripEstimatorSectionState();
}

class _InteractiveTripEstimatorSectionState
    extends State<InteractiveTripEstimatorSection> {
  int _selectedIndex = 0;
  int _people = 2;

  @override
  Widget build(BuildContext context) {
    final items = widget.destinations.take(4).toList();
    if (items.isEmpty) return const SizedBox.shrink();

    final selected = items[_selectedIndex.clamp(0, items.length - 1)];
    final total = selected.price * _people;
    final isDesktop = widget.isDesktop;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isDesktop ? 40 : 22),
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppRadius.container),
      ),
      child: isDesktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 6,
                  child: _EstimatorControls(
                    items: items,
                    selectedIndex: _selectedIndex,
                    people: _people,
                    total: total,
                    isDesktop: true,
                    onSelectDestination: (i) =>
                        setState(() => _selectedIndex = i),
                    onChangePeople: (p) => setState(() => _people = p),
                    onReserve: () => widget.onReserve(selected),
                    onOpenDetail: () => widget.onOpenDetail(selected),
                  ),
                ),
                const SizedBox(width: 40),
                Expanded(
                  flex: 5,
                  child: _EstimatorVisualCard(
                    destination: selected,
                    people: _people,
                    total: total,
                    onTap: () => widget.onOpenDetail(selected),
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _EstimatorVisualCard(
                  destination: selected,
                  people: _people,
                  total: total,
                  onTap: () => widget.onOpenDetail(selected),
                ),
                const SizedBox(height: 24),
                _EstimatorControls(
                  items: items,
                  selectedIndex: _selectedIndex,
                  people: _people,
                  total: total,
                  isDesktop: false,
                  onSelectDestination: (i) =>
                      setState(() => _selectedIndex = i),
                  onChangePeople: (p) => setState(() => _people = p),
                  onReserve: () => widget.onReserve(selected),
                  onOpenDetail: () => widget.onOpenDetail(selected),
                ),
              ],
            ),
    );
  }
}

class _EstimatorControls extends StatelessWidget {
  const _EstimatorControls({
    required this.items,
    required this.selectedIndex,
    required this.people,
    required this.total,
    required this.isDesktop,
    required this.onSelectDestination,
    required this.onChangePeople,
    required this.onReserve,
    required this.onOpenDetail,
  });

  final List<Destination> items;
  final int selectedIndex;
  final int people;
  final int total;
  final bool isDesktop;
  final ValueChanged<int> onSelectDestination;
  final ValueChanged<int> onChangePeople;
  final VoidCallback onReserve;
  final VoidCallback onOpenDetail;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('SIMULASI CEPAT', style: AppTypography.eyebrow),
        const SizedBox(height: 8),
        Text(
          'Hitung estimasi kunjunganmu\ndalam hitungan detik.',
          style: AppTypography.displaySection(isDesktop: isDesktop),
        ),
        const SizedBox(height: 12),
        Text(
          'Pilih destinasi dan atur jumlah rombongan untuk melihat total tiket transparan sebelum memesan.',
          style: textTheme.bodyMedium?.copyWith(height: 1.55),
        ),
        const SizedBox(height: 22),

        // Destination Selector Pills
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(items.length, (i) {
            final active = i == selectedIndex;
            return Material(
              color: active ? AppColors.textPrimary : AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: InkWell(
                onTap: () => onSelectDestination(i),
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  child: Text(
                    items[i].name,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: active ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 22),

        // People Counter Row
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Jumlah Pengunjung', style: textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    'Mendukung 1–100 orang per reservasi',
                    style: textTheme.labelSmall,
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Kurangi',
                    onPressed: people > 1
                        ? () => onChangePeople(people - 1)
                        : null,
                    icon: const Icon(Icons.remove_rounded, size: 18),
                  ),
                  SizedBox(
                    width: 34,
                    child: Text(
                      '$people',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Tambah',
                    onPressed: people < 100
                        ? () => onChangePeople(people + 1)
                        : null,
                    icon: const Icon(Icons.add_rounded, size: 18),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Actions
        Wrap(
          spacing: 12,
          runSpacing: 10,
          children: [
            FilledButton.icon(
              onPressed: onReserve,
              icon: const Icon(Icons.arrow_forward_rounded, size: 17),
              iconAlignment: IconAlignment.end,
              label: Text('Reservasi · ${formatRupiah(total)}'),
            ),
            OutlinedButton(
              onPressed: onOpenDetail,
              child: const Text('Lihat Detail'),
            ),
          ],
        ),
      ],
    );
  }
}

class _EstimatorVisualCard extends StatelessWidget {
  const _EstimatorVisualCard({
    required this.destination,
    required this.people,
    required this.total,
    required this.onTap,
  });

  final Destination destination;
  final int people;
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.photo),
        child: AspectRatio(
          aspectRatio: 4 / 3,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                child: destination.imageUrl != null
                    ? CachedNetworkImage(
                        key: ValueKey(destination.id),
                        imageUrl: destination.imageUrl!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                        placeholder: (_, _) =>
                            Container(color: AppColors.border),
                        errorWidget: (_, _, _) =>
                            Container(color: AppColors.border),
                      )
                    : Container(color: AppColors.border),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.45, 1.0],
                    colors: [Colors.transparent, Color(0xD9111111)],
                  ),
                ),
              ),
              Positioned(
                left: 20,
                right: 20,
                bottom: 18,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            destination.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${destination.location} · $people orang',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.82),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      formatRupiah(total),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 3. Compact Editorial Trust Strip (menggantikan dinding teks Cara Kerja).
class EditorialTrustStrip extends StatelessWidget {
  const EditorialTrustStrip({required this.isDesktop, super.key});

  final bool isDesktop;

  static const _items = [
    (
      title: 'Harga Tiket Transparan',
      subtitle: 'Langsung dari data resmi pengelola destinasi.',
    ),
    (
      title: 'Rombongan 1–100 Orang',
      subtitle: 'Cocok untuk solo trip, keluarga, maupun komunitas.',
    ),
    (
      title: 'Status Tiket Real-Time',
      subtitle: 'Pantau konfirmasi kunjungan rapi dalam satu akun.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    if (isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < _items.length; i++) ...[
            if (i > 0) const SizedBox(width: 28),
            Expanded(
              child: Container(
                padding: const EdgeInsets.only(top: 16),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _items[i].title,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(_items[i].subtitle, style: textTheme.bodyMedium),
                  ],
                ),
              ),
            ),
          ],
        ],
      );
    }

    return Column(
      children: [
        for (var i = 0; i < _items.length; i++) ...[
          if (i > 0) const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 14),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _items[i].title,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(_items[i].subtitle, style: textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// 4. Minimalist Multi-Column Footer.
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
