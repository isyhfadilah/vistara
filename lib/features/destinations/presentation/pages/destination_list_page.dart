import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../domain/destination.dart';
import '../providers/destinations_provider.dart';

enum _SortOption {
  recommended('Rekomendasi'),
  cheapest('Termurah'),
  priciest('Termahal');

  const _SortOption(this.label);
  final String label;
}

const _categoryMeta = <({String key, String label, IconData icon})>[
  (key: 'Semua', label: 'Semua', icon: Icons.grid_view_rounded),
  (key: 'Gunung', label: 'Gunung', icon: Icons.terrain_rounded),
  (key: 'Pantai', label: 'Pantai', icon: Icons.waves_rounded),
  (key: 'Budaya', label: 'Budaya', icon: Icons.temple_hindu_rounded),
  (key: 'Disimpan', label: 'Disimpan', icon: Icons.bookmark_rounded),
];

class DestinationListPage extends ConsumerStatefulWidget {
  const DestinationListPage({super.key});

  @override
  ConsumerState<DestinationListPage> createState() =>
      _DestinationListPageState();
}

class _DestinationListPageState extends ConsumerState<DestinationListPage> {
  final _searchController = TextEditingController();
  _SortOption _sort = _SortOption.recommended;

  @override
  void initState() {
    super.initState();
    _searchController.text = ref.read(destinationSearchProvider);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    ref.read(destinationSearchProvider.notifier).clear();
  }

  void _openDetail(Destination dest) {
    context.pushNamed(
      'destination-detail',
      pathParameters: {'id': dest.id},
    );
  }

  List<Destination> _applySort(List<Destination> items) {
    final copy = [...items];
    switch (_sort) {
      case _SortOption.recommended:
        return copy;
      case _SortOption.cheapest:
        copy.sort((a, b) => a.price.compareTo(b.price));
        return copy;
      case _SortOption.priciest:
        copy.sort((a, b) => b.price.compareTo(a.price));
        return copy;
    }
  }

  @override
  Widget build(BuildContext context) {
    final remoteAsync = ref.watch(remoteDestinationsProvider);
    final rawDestinations = ref.watch(filteredDestinationsProvider);
    final destinations = _applySort(rawDestinations);
    final featured = ref.watch(featuredDestinationsProvider);
    final query = ref.watch(destinationSearchProvider);
    final selectedCategory = ref.watch(destinationCategoryProvider);
    final savedIds = ref.watch(savedDestinationsProvider);

    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 820;
    final pageX = isDesktop ? 28.0 : 16.0;
    final showPopularStrip =
        query.trim().isEmpty &&
        selectedCategory == 'Semua' &&
        featured.isNotEmpty;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // 1. Traveloka-style Terracotta Coral Search Header
          SliverToBoxAdapter(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primary, AppColors.primaryGradientEnd],
                ),
              ),
              child: SafeArea(
                top: !isDesktop,
                bottom: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1160),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        pageX,
                        isDesktop ? 28 : 16,
                        pageX,
                        isDesktop ? 28 : 22,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (!isDesktop) ...[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                InkWell(
                                  onTap: () => context.goNamed('landing'),
                                  child: Image.asset(
                                    'assets/branding/vistara_logo_white.png',
                                    height: 24,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      context.goNamed('reservations'),
                                  style: TextButton.styleFrom(
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text(
                                    'Perjalananku',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                          ],
                          Text(
                            'Jelajah Destinasi Nusantara',
                            style: TextStyle(
                              fontSize: isDesktop ? 28 : 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.6,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Cari destinasi wisata, bandingkan harga tiket, dan reservasi langsung.',
                            style: TextStyle(
                              fontSize: isDesktop ? 14.5 : 13,
                              color: Colors.white.withValues(alpha: 0.88),
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Crisp White Traveloka-Style Search Bar
                          Container(
                            padding: const EdgeInsets.fromLTRB(14, 4, 6, 4),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.14),
                                  blurRadius: 18,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.search_rounded,
                                  size: 20,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextField(
                                    controller: _searchController,
                                    onChanged: (value) => ref
                                        .read(
                                          destinationSearchProvider.notifier,
                                        )
                                        .update(value),
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      color: AppColors.textPrimary,
                                    ),
                                    decoration: const InputDecoration(
                                      hintText:
                                          'Cari kota atau destinasi (mis. Bali, Bromo, Labuan Bajo)...',
                                      hintStyle: TextStyle(
                                        fontSize: 13.5,
                                        color: AppColors.textMuted,
                                      ),
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      filled: false,
                                      isDense: true,
                                      contentPadding: EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                    ),
                                  ),
                                ),
                                if (query.isNotEmpty)
                                  IconButton(
                                    tooltip: 'Hapus',
                                    onPressed: _clearSearch,
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 18,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // 2. Traveloka-style Category Icon Shortcuts Bar
          SliverToBoxAdapter(
            child: Container(
              color: AppColors.surface,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1160),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(
                      horizontal: pageX,
                      vertical: 16,
                    ),
                    child: Row(
                      children: [
                        for (final cat in _categoryMeta) ...[
                          _TravelokaCategoryTile(
                            label: cat.label,
                            icon: cat.icon,
                            selected: selectedCategory == cat.key,
                            onTap: () => ref
                                .read(destinationCategoryProvider.notifier)
                                .select(cat.key),
                          ),
                          const SizedBox(width: 12),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: Divider(height: 1)),

          // 3. Popular Horizontal Carousel (when unfiltered)
          if (showPopularStrip)
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1160),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(pageX, 24, pageX, 14),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.local_fire_department_rounded,
                              size: 20,
                              color: AppColors.secondary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Destinasi Populer',
                                style: textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 248,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: EdgeInsets.symmetric(horizontal: pageX),
                          itemCount: featured.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 14),
                          itemBuilder: (context, index) {
                            final item = featured[index];
                            return SizedBox(
                              width: 256,
                              child: _TravelokaDestinationCard(
                                destination: item,
                                isSaved: savedIds.contains(item.id),
                                compact: true,
                                onTap: () => _openDetail(item),
                                onToggleSave: () => ref
                                    .read(savedDestinationsProvider.notifier)
                                    .toggle(item.id),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // 4. Catalog Header + Sort Filter Bar
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1160),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(pageX, 28, pageX, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              selectedCategory == 'Semua'
                                  ? 'Semua Destinasi'
                                  : 'Kategori $selectedCategory',
                              style: textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            '${destinations.length} tempat',
                            style: textTheme.bodyMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            const Text(
                              'Urutkan:',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            for (final option in _SortOption.values) ...[
                              ChoiceChip(
                                label: Text(option.label),
                                selected: _sort == option,
                                showCheckmark: false,
                                selectedColor: AppColors.primarySoft,
                                backgroundColor: AppColors.surface,
                                side: BorderSide(
                                  color: _sort == option
                                      ? AppColors.primary
                                      : AppColors.border,
                                ),
                                labelStyle: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: _sort == option
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: _sort == option
                                      ? AppColors.primaryDark
                                      : AppColors.textPrimary,
                                ),
                                onSelected: (_) =>
                                    setState(() => _sort = option),
                              ),
                              const SizedBox(width: 8),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 5. Traveloka-style Clean White Grid (Loading / Error / Empty / Data)
          if (remoteAsync.isLoading && destinations.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (remoteAsync.hasError && destinations.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.cloud_off_rounded,
                        size: 40,
                        color: AppColors.error,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Gagal memuat destinasi',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        remoteAsync.error.toString(),
                        style: textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () =>
                            ref.invalidate(remoteDestinationsProvider),
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else if (destinations.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        selectedCategory == 'Disimpan'
                            ? Icons.bookmark_border_rounded
                            : Icons.search_off_rounded,
                        size: 40,
                        color: AppColors.textMuted,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        selectedCategory == 'Disimpan'
                            ? 'Belum ada destinasi disimpan'
                            : 'Destinasi tidak ditemukan',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        selectedCategory == 'Disimpan'
                            ? 'Ketuk ikon bookmark pada kartu untuk menyimpannya.'
                            : 'Coba kata kunci lain atau tampilkan semua destinasi.',
                        style: textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: () {
                          _clearSearch();
                          ref
                              .read(destinationCategoryProvider.notifier)
                              .select('Semua');
                        },
                        child: const Text('Reset Filter'),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1160),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(pageX, 4, pageX, 44),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final maxW = constraints.maxWidth;
                        final crossAxisCount = maxW >= 920
                            ? 3
                            : maxW >= 580
                            ? 2
                            : 1;
                        const spacing = 18.0;
                        final itemWidth =
                            (maxW - (crossAxisCount - 1) * spacing) /
                            crossAxisCount;
                        final photoHeight = itemWidth * 9 / 16;
                        final cardHeight = photoHeight + 132;

                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: destinations.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                mainAxisSpacing: spacing,
                                crossAxisSpacing: spacing,
                                mainAxisExtent: cardHeight,
                              ),
                          itemBuilder: (context, index) {
                            final item = destinations[index];
                            return _TravelokaDestinationCard(
                              destination: item,
                              isSaved: savedIds.contains(item.id),
                              onTap: () => _openDetail(item),
                              onToggleSave: () => ref
                                  .read(savedDestinationsProvider.notifier)
                                  .toggle(item.id),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TravelokaCategoryTile extends StatelessWidget {
  const _TravelokaCategoryTile({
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
      color: selected ? AppColors.primarySoft : AppColors.background,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? AppColors.primary : AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  color: selected
                      ? AppColors.primaryDark
                      : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TravelokaDestinationCard extends StatelessWidget {
  const _TravelokaDestinationCard({
    required this.destination,
    required this.isSaved,
    required this.onTap,
    required this.onToggleSave,
    this.compact = false,
  });

  final Destination destination;
  final bool isSaved;
  final VoidCallback onTap;
  final VoidCallback onToggleSave;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Photo Header
            AspectRatio(
              aspectRatio: compact ? 16 / 9 : 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (destination.imageUrl != null)
                    CachedNetworkImage(
                      imageUrl: destination.imageUrl!,
                      fit: BoxFit.cover,
                      placeholder: (_, _) =>
                          Container(color: AppColors.surfaceSubtle),
                      errorWidget: (_, _, _) => Container(
                        color: AppColors.surfaceSubtle,
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.landscape_outlined,
                          color: AppColors.textMuted,
                        ),
                      ),
                    )
                  else
                    Container(color: AppColors.surfaceSubtle),
                  Positioned(
                    left: 10,
                    top: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.62),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        destination.category,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Material(
                      color: Colors.white.withValues(alpha: 0.92),
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: onToggleSave,
                        child: SizedBox(
                          width: 32,
                          height: 32,
                          child: Icon(
                            isSaved
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            size: 17,
                            color: isSaved
                                ? AppColors.secondary
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Scannable Card Body
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      destination.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 3),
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
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: formatRupiah(destination.price),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const TextSpan(
                                  text: ' / org',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const Text(
                          'Detail →',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
