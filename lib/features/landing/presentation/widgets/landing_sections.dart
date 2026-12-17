import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../destinations/domain/destination.dart';
import '../../../destinations/presentation/widgets/poster_destination_card.dart';

/// 1. Editorial Asymmetric Story Spread (ref: Aman / Kinfolk / NatGeo).
/// Memecah ritme kotak simetris dengan spread majalah: foto besar + narasi lega.
class EditorialStorySpread extends StatelessWidget {
  const EditorialStorySpread({
    required this.destination,
    required this.isDesktop,
    required this.onOpenDestination,
    required this.onReserve,
    super.key,
  });

  final Destination destination;
  final bool isDesktop;
  final VoidCallback onOpenDestination;
  final VoidCallback onReserve;

  @override
  Widget build(BuildContext context) {
    final photo = GestureDetector(
      onTap: onOpenDestination,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: AspectRatio(
          aspectRatio: isDesktop ? 4 / 5 : 4 / 3,
          child: destination.imageUrl != null
              ? CachedNetworkImage(
                  imageUrl: destination.imageUrl!,
                  fit: BoxFit.cover,
                  placeholder: (_, _) =>
                      Container(color: AppColors.surfaceSubtle),
                  errorWidget: (_, _, _) =>
                      Container(color: AppColors.surfaceSubtle),
                )
              : Container(color: AppColors.surfaceSubtle),
        ),
      ),
    );

    final story = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 24, height: 2, color: AppColors.primary),
            const SizedBox(width: 10),
            const Text('SOROTAN MINGGU INI', style: AppTypography.eyebrow),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          destination.name,
          style: AppTypography.displaySection(isDesktop: isDesktop),
        ),
        const SizedBox(height: 8),
        Text(
          destination.location,
          style: AppTypography.editorialSerif(
            size: isDesktop ? 22 : 18,
            color: AppColors.primary,
            italic: true,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          destination.description,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppColors.textSecondary,
            height: 1.7,
            fontSize: isDesktop ? 16 : 14.5,
          ),
        ),
        const SizedBox(height: 28),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: AppColors.border),
              bottom: BorderSide(color: AppColors.border),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TIKET MASUK',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${formatRupiah(destination.price)} / orang',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'KATEGORI',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      destination.category,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 14,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton.icon(
              onPressed: onReserve,
              icon: const Icon(Icons.arrow_forward_rounded, size: 17),
              iconAlignment: IconAlignment.end,
              label: const Text('Pesan Kunjungan'),
            ),
            TextButton(
              onPressed: onOpenDestination,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              ),
              child: const Text(
                'Baca Detail Lengkap →',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ],
    );

    if (isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(flex: 6, child: photo),
          const SizedBox(width: 64),
          Expanded(flex: 5, child: story),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        photo,
        const SizedBox(height: 28),
        story,
      ],
    );
  }
}

/// 2. Editorial Magazine Gallery dengan tab bergaris bawah Terracotta Coral.
/// Foto bersih tanpa teks bertumpuk; tipografi editorial tenang di bawah foto.
class EditorialGallerySection extends StatefulWidget {
  const EditorialGallerySection({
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
  State<EditorialGallerySection> createState() =>
      _EditorialGallerySectionState();
}

class _EditorialGallerySectionState extends State<EditorialGallerySection> {
  String _selectedCategory = 'Semua';

  static const _categories = <String>['Semua', 'Gunung', 'Pantai', 'Budaya'];

  @override
  Widget build(BuildContext context) {
    final filtered = _selectedCategory == 'Semua'
        ? widget.destinations
        : widget.destinations
              .where((d) => d.category == _selectedCategory)
              .toList();
    final isDesktop = widget.isDesktop;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Editorial Section Header
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('KURASI NUSANTARA', style: AppTypography.eyebrow),
                  const SizedBox(height: 8),
                  Text.rich(
                    TextSpan(
                      style: AppTypography.displaySection(isDesktop: isDesktop),
                      children: [
                        const TextSpan(text: 'Pilih '),
                        TextSpan(
                          text: 'rute perjalananmu.',
                          style: AppTypography.editorialSerif(
                            size: isDesktop ? 44 : 30,
                            color: AppColors.primary,
                            italic: true,
                          ),
                        ),
                      ],
                    ),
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
              child: const Text('Semua Destinasi →'),
            ),
          ],
        ),
        const SizedBox(height: 22),

        // Editorial Underline Category Tabs (bukan chip generik)
        Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final cat in _categories) ...[
                  _UnderlineCategoryTab(
                    label: cat,
                    selected: _selectedCategory == cat,
                    onTap: () => setState(() => _selectedCategory = cat),
                  ),
                  const SizedBox(width: 28),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 30),

        // Borderless Magazine Grid
        if (filtered.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: Column(
                children: [
                  Text(
                    'Belum ada destinasi di kategori ini.',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () =>
                        setState(() => _selectedCategory = 'Semua'),
                    child: const Text('Tampilkan Semua'),
                  ),
                ],
              ),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final maxW = constraints.maxWidth;
              final crossAxisCount = maxW >= 900
                  ? 3
                  : maxW >= 580
                  ? 2
                  : 1;
              final spacing = isDesktop ? 24.0 : 18.0;
              final itemWidth =
                  (maxW - (crossAxisCount - 1) * spacing) / crossAxisCount;
              final cardHeight = (itemWidth * 1.22).clamp(340.0, 440.0);

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filtered.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: spacing,
                  mainAxisSpacing: 26,
                  mainAxisExtent: cardHeight,
                ),
                itemBuilder: (context, index) {
                  final dest = filtered[index];
                  return PosterDestinationCard(
                    destination: dest,
                    isSaved: widget.savedIds.contains(dest.id),
                    onTap: () => widget.onOpenDestination(dest),
                    onToggleSave: () => widget.onToggleSave(dest.id),
                  );
                },
              );
            },
          ),
      ],
    );
  }
}

class _UnderlineCategoryTab extends StatelessWidget {
  const _UnderlineCategoryTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.only(bottom: 12, top: 4),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? AppColors.primary : Colors.transparent,
              width: 2.5,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.textPrimary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _MagazineDestinationCard extends StatelessWidget {
  const _MagazineDestinationCard({
    required this.destination,
    required this.isSaved,
    required this.onTap,
    required this.onToggleSave,
  });

  final Destination destination;
  final bool isSaved;
  final VoidCallback onTap;
  final VoidCallback onToggleSave;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 5 / 4,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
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
                    )
                  else
                    Container(color: AppColors.surfaceSubtle),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Material(
                      color: AppColors.background.withValues(alpha: 0.92),
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: onToggleSave,
                        child: SizedBox(
                          width: 34,
                          height: 34,
                          child: Icon(
                            isSaved
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            size: 17,
                            color: isSaved
                                ? AppColors.primary
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                destination.category.toUpperCase(),
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: AppColors.primary,
                ),
              ),
              const Text(
                '  ·  ',
                style: TextStyle(color: AppColors.textMuted, fontSize: 11),
              ),
              Expanded(
                child: Text(
                  destination.location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            destination.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.editorialSerif(
              size: 23,
              color: AppColors.textPrimary,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            destination.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodyMedium?.copyWith(fontSize: 13, height: 1.45),
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${formatRupiah(destination.price)} / orang',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Jelajahi →',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 3. Full-Bleed Signature Terracotta Coral Band (#D95D39).
/// Momen ikonik khas Vistara yang membuat warna brand langsung melekat di ingatan,
/// dilengkapi kalkulator estimasi kunjungan real-time.
class SignatureTerracottaBand extends StatefulWidget {
  const SignatureTerracottaBand({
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
  State<SignatureTerracottaBand> createState() =>
      _SignatureTerracottaBandState();
}

class _SignatureTerracottaBandState extends State<SignatureTerracottaBand> {
  int _selectedIndex = 0;
  int _people = 2;

  @override
  Widget build(BuildContext context) {
    final items = widget.destinations.take(4).toList();
    if (items.isEmpty) return const SizedBox.shrink();

    final selected = items[_selectedIndex.clamp(0, items.length - 1)];
    final total = selected.price * _people;
    final isDesktop = widget.isDesktop;

    final leftColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Image.asset(
          'assets/branding/vistara_logo_white.png',
          height: 26,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 22),
        Text.rich(
          TextSpan(
            style: AppTypography.displaySection(
              isDesktop: isDesktop,
              color: Colors.white,
            ),
            children: [
              const TextSpan(text: 'Rencanakan kunjunganmu,\n'),
              TextSpan(
                text: 'tanpa menunggu nanti.',
                style: AppTypography.editorialSerif(
                  size: isDesktop ? 44 : 30,
                  color: const Color(0xFFFFE4D6),
                  italic: true,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Text(
            'Pilih destinasi favorit, tentukan jumlah rombongan (1–100 orang), dan lihat estimasi total tiket secara langsung.',
            style: TextStyle(
              fontSize: 15,
              height: 1.6,
              color: Colors.white.withValues(alpha: 0.88),
            ),
          ),
        ),
        const SizedBox(height: 26),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(items.length, (i) {
            final active = i == _selectedIndex;
            return Material(
              color: active
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: InkWell(
                onTap: () => setState(() => _selectedIndex = i),
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 9,
                  ),
                  child: Text(
                    items[i].name,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: active ? AppColors.primaryDark : Colors.white,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );

    final ticketCard = Container(
      padding: EdgeInsets.all(isDesktop ? 30 : 22),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      selected.location.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      selected.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.editorialSerif(
                        size: 26,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                formatRupiah(selected.price),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const Divider(height: 28),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Jumlah Pengunjung',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Fleksibel 1–100 orang',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Kurangi',
                      onPressed: _people > 1
                          ? () => setState(() => _people--)
                          : null,
                      icon: const Icon(Icons.remove_rounded, size: 18),
                    ),
                    SizedBox(
                      width: 30,
                      child: Text(
                        '$_people',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Tambah',
                      onPressed: _people < 100
                          ? () => setState(() => _people++)
                          : null,
                      icon: const Icon(Icons.add_rounded, size: 18),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 28),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Estimasi Total',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  formatRupiah(total),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => widget.onReserve(selected),
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              iconAlignment: IconAlignment.end,
              label: const Text('Buat Reservasi Sekarang'),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => widget.onOpenDetail(selected),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
              ),
              child: const Text('Lihat Detail Destinasi'),
            ),
          ),
        ],
      ),
    );

    return Container(
      width: double.infinity,
      color: AppColors.primary,
      padding: EdgeInsets.symmetric(vertical: isDesktop ? 84 : 52),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1220),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: isDesktop ? 40 : 20),
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(flex: 6, child: leftColumn),
                      const SizedBox(width: 56),
                      Expanded(flex: 5, child: ticketCard),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      leftColumn,
                      const SizedBox(height: 32),
                      ticketCard,
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// 4. Full-Bleed Warm Espresso Editorial Footer (#161311).
class EditorialDarkFooter extends StatelessWidget {
  const EditorialDarkFooter({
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
    return Container(
      width: double.infinity,
      color: AppColors.darkCanvas,
      padding: EdgeInsets.symmetric(vertical: isDesktop ? 56 : 40),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1220),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: isDesktop ? 40 : 20),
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
                              'assets/branding/vistara_logo_white.png',
                              height: 26,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Jelajah destinasi, atur kunjunganmu.\nKatalog wisata & reservasi Nusantara.',
                              style: TextStyle(
                                fontSize: 14,
                                height: 1.6,
                                color: Colors.white.withValues(alpha: 0.68),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      _DarkFooterColumn(
                        title: 'NAVIGASI',
                        links: [
                          ('Jelajah Destinasi', onExplore),
                          ('Reservasi Saya', onReservations),
                          ('Masuk Akun', onLogin),
                        ],
                      ),
                      const SizedBox(width: 64),
                      _DarkFooterColumn(
                        title: 'VISTARA',
                        links: [
                          ('Kelompok 4 · Mobile Community', onExplore),
                          ('Web & Android', onExplore),
                        ],
                      ),
                    ],
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.asset(
                        'assets/branding/vistara_logo_white.png',
                        height: 26,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Jelajah destinasi, atur kunjunganmu.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withValues(alpha: 0.68),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 16,
                        runSpacing: 8,
                        children: [
                          TextButton(
                            onPressed: onExplore,
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Jelajah'),
                          ),
                          TextButton(
                            onPressed: onReservations,
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Reservasi'),
                          ),
                          TextButton(
                            onPressed: onLogin,
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFFFFB499),
                            ),
                            child: const Text('Masuk'),
                          ),
                        ],
                      ),
                    ],
                  ),
                const SizedBox(height: 36),
                Divider(color: Colors.white.withValues(alpha: 0.14)),
                const SizedBox(height: 20),
                Text(
                  '© 2026 Vistara · Mobile Community Solution (Kelompok 4)',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.50),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DarkFooterColumn extends StatelessWidget {
  const _DarkFooterColumn({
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
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.6,
            color: Color(0xFFFFB499),
          ),
        ),
        const SizedBox(height: 14),
        for (final (label, onTap) in links)
          InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withValues(alpha: 0.78),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
