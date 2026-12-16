import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../reservations/domain/reservation.dart';
import '../../../reservations/presentation/providers/reservations_provider.dart';
import '../../domain/destination.dart';
import '../providers/destinations_provider.dart';
import '../widgets/bento_destination_tile.dart';
import '../widgets/immersive_hero_header.dart';

class DestinationListPage extends ConsumerStatefulWidget {
  const DestinationListPage({super.key});

  @override
  ConsumerState<DestinationListPage> createState() =>
      _DestinationListPageState();
}

class _DestinationListPageState extends ConsumerState<DestinationListPage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDetail(Destination dest) {
    context.pushNamed(
      'destination-detail',
      pathParameters: {'id': dest.id},
    );
  }

  @override
  Widget build(BuildContext context) {
    final destinations = ref.watch(filteredDestinationsProvider);
    final featured = ref.watch(featuredDestinationsProvider);
    final query = ref.watch(destinationSearchProvider);
    final selectedCategory = ref.watch(destinationCategoryProvider);
    final savedIds = ref.watch(savedDestinationsProvider);
    final activeReservationCount = ref
        .watch(reservationsProvider)
        .where(
          (r) =>
              r.status == ReservationStatus.pending ||
              r.status == ReservationStatus.confirmed,
        )
        .length;

    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // 1. Immersive Full-Bleed Cinematic Hero + Floating Search Pill
          SliverToBoxAdapter(
            child: ImmersiveHeroHeader(
              featured: featured,
              activeReservationCount: activeReservationCount,
              searchController: _searchController,
              searchQuery: query,
              onSearchChanged: (value) =>
                  ref.read(destinationSearchProvider.notifier).update(value),
              onClearSearch: () {
                _searchController.clear();
                ref.read(destinationSearchProvider.notifier).clear();
              },
              onTapReservations: () => context.goNamed('reservations'),
              onTapDestination: _openDetail,
            ),
          ),

          // 2. Editorial Category Selector (High-Contrast Ink Pills)
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 6),
                  child: Row(
                    children: [
                      for (final category in destinationCategories) ...[
                        _EditorialFilterChip(
                          label: category,
                          selected: selectedCategory == category,
                          onTap: () => ref
                              .read(destinationCategoryProvider.notifier)
                              .select(category),
                        ),
                        const SizedBox(width: 10),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 3. Editorial Section Heading
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'KURASI NUSANTARA',
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.4,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            selectedCategory == 'Semua'
                                ? 'Jelajah Destinasi'
                                : 'Destinasi $selectedCategory',
                            style: textTheme.headlineMedium,
                          ),
                        ],
                      ),
                      Text(
                        '${destinations.length} tempat',
                        style: textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 4. Asymmetric Magazine Bento Grid (or Empty State)
          if (destinations.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(32, 32, 32, 110),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        selectedCategory == 'Disimpan'
                            ? Icons.favorite_border_rounded
                            : Icons.search_off_rounded,
                        size: 38,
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
                            ? 'Ketuk ikon hati pada foto destinasi untuk menyimpannya.'
                            : 'Coba kata kunci lain atau lihat semua destinasi.',
                        style: textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: () {
                          _searchController.clear();
                          ref.read(destinationSearchProvider.notifier).clear();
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
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 108),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth >= 700;
                        return isWide
                            ? _DesktopBentoGrid(
                                items: destinations,
                                savedIds: savedIds,
                                onTap: _openDetail,
                                onToggleSave: (id) => ref
                                    .read(savedDestinationsProvider.notifier)
                                    .toggle(id),
                              )
                            : _MobileBentoGrid(
                                items: destinations,
                                savedIds: savedIds,
                                onTap: _openDetail,
                                onToggleSave: (id) => ref
                                    .read(savedDestinationsProvider.notifier)
                                    .toggle(id),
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

/// Asymmetric Bento Grid untuk layar lebar (Desktop/Tablet):
/// Tiap blok 3 item membentuk komposisi 60/40 bergantian (kiri besar → kanan 2 tumpuk, lalu sebaliknya).
class _DesktopBentoGrid extends StatelessWidget {
  const _DesktopBentoGrid({
    required this.items,
    required this.savedIds,
    required this.onTap,
    required this.onToggleSave,
  });

  final List<Destination> items;
  final Set<String> savedIds;
  final ValueChanged<Destination> onTap;
  final ValueChanged<String> onToggleSave;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    var i = 0;
    var blockIndex = 0;

    while (i < items.length) {
      final remaining = items.length - i;

      if (remaining >= 3) {
        final a = items[i];
        final b = items[i + 1];
        final c = items[i + 2];
        final reversed = blockIndex.isOdd;

        final largeTile = Expanded(
          flex: 3,
          child: BentoDestinationTile(
            destination: a,
            isSaved: savedIds.contains(a.id),
            variant: BentoTileVariant.large,
            height: 416,
            onTap: () => onTap(a),
            onToggleSave: () => onToggleSave(a.id),
          ),
        );

        final stackedTiles = Expanded(
          flex: 2,
          child: Column(
            children: [
              BentoDestinationTile(
                destination: b,
                isSaved: savedIds.contains(b.id),
                variant: BentoTileVariant.compact,
                height: 200,
                onTap: () => onTap(b),
                onToggleSave: () => onToggleSave(b.id),
              ),
              const SizedBox(height: 16),
              BentoDestinationTile(
                destination: c,
                isSaved: savedIds.contains(c.id),
                variant: BentoTileVariant.compact,
                height: 200,
                onTap: () => onTap(c),
                onToggleSave: () => onToggleSave(c.id),
              ),
            ],
          ),
        );

        rows.add(
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: reversed
                ? [stackedTiles, const SizedBox(width: 16), largeTile]
                : [largeTile, const SizedBox(width: 16), stackedTiles],
          ),
        );
        i += 3;
        blockIndex++;
      } else if (remaining == 2) {
        final a = items[i];
        final b = items[i + 1];
        rows.add(
          Row(
            children: [
              Expanded(
                flex: 3,
                child: BentoDestinationTile(
                  destination: a,
                  isSaved: savedIds.contains(a.id),
                  variant: BentoTileVariant.wide,
                  height: 280,
                  onTap: () => onTap(a),
                  onToggleSave: () => onToggleSave(a.id),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: BentoDestinationTile(
                  destination: b,
                  isSaved: savedIds.contains(b.id),
                  variant: BentoTileVariant.compact,
                  height: 280,
                  onTap: () => onTap(b),
                  onToggleSave: () => onToggleSave(b.id),
                ),
              ),
            ],
          ),
        );
        i += 2;
      } else {
        final a = items[i];
        rows.add(
          BentoDestinationTile(
            destination: a,
            isSaved: savedIds.contains(a.id),
            variant: BentoTileVariant.wide,
            height: 280,
            onTap: () => onTap(a),
            onToggleSave: () => onToggleSave(a.id),
          ),
        );
        i += 1;
      }

      if (i < items.length) {
        rows.add(const SizedBox(height: 16));
      }
    }

    return Column(children: rows);
  }
}

/// Asymmetric Bento Grid untuk layar Mobile:
/// 1 kartu lebar panoramik → diikuti 2 kartu berdampingan → berulang.
class _MobileBentoGrid extends StatelessWidget {
  const _MobileBentoGrid({
    required this.items,
    required this.savedIds,
    required this.onTap,
    required this.onToggleSave,
  });

  final List<Destination> items;
  final Set<String> savedIds;
  final ValueChanged<Destination> onTap;
  final ValueChanged<String> onToggleSave;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    var i = 0;

    while (i < items.length) {
      final first = items[i];
      rows.add(
        BentoDestinationTile(
          destination: first,
          isSaved: savedIds.contains(first.id),
          variant: BentoTileVariant.wide,
          height: 240,
          onTap: () => onTap(first),
          onToggleSave: () => onToggleSave(first.id),
        ),
      );
      i++;

      if (i < items.length) {
        rows.add(const SizedBox(height: 14));
        if (i + 1 < items.length) {
          final left = items[i];
          final right = items[i + 1];
          rows.add(
            Row(
              children: [
                Expanded(
                  child: BentoDestinationTile(
                    destination: left,
                    isSaved: savedIds.contains(left.id),
                    variant: BentoTileVariant.compact,
                    height: 210,
                    onTap: () => onTap(left),
                    onToggleSave: () => onToggleSave(left.id),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: BentoDestinationTile(
                    destination: right,
                    isSaved: savedIds.contains(right.id),
                    variant: BentoTileVariant.compact,
                    height: 210,
                    onTap: () => onTap(right),
                    onToggleSave: () => onToggleSave(right.id),
                  ),
                ),
              ],
            ),
          );
          i += 2;
        } else {
          final single = items[i];
          rows.add(
            BentoDestinationTile(
              destination: single,
              isSaved: savedIds.contains(single.id),
              variant: BentoTileVariant.wide,
              height: 220,
              onTap: () => onTap(single),
              onToggleSave: () => onToggleSave(single.id),
            ),
          );
          i++;
        }
      }

      if (i < items.length) {
        rows.add(const SizedBox(height: 14));
      }
    }

    return Column(children: rows);
  }
}

class _EditorialFilterChip extends StatelessWidget {
  const _EditorialFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.textPrimary : AppColors.surface,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? AppColors.textPrimary : AppColors.border,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
