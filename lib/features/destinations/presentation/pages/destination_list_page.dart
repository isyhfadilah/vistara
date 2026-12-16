import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../reservations/domain/reservation.dart';
import '../../../reservations/presentation/providers/reservations_provider.dart';
import '../providers/destinations_provider.dart';
import '../widgets/destination_card.dart';
import '../widgets/featured_destination_card.dart';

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

  IconData _categoryIcon(String category) => switch (category) {
        'Semua' => Icons.grid_view_rounded,
        'Gunung' => Icons.terrain_outlined,
        'Pantai' => Icons.waves_rounded,
        'Budaya' => Icons.temple_hindu_outlined,
        'Disimpan' => Icons.favorite_border_rounded,
        _ => Icons.explore_outlined,
      };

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

    final showFeatured = query.trim().isEmpty && selectedCategory == 'Semua';
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            // 1. Crisp Pure-White Minimalist Header + Clean Search Pill
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Image.asset(
                              'assets/branding/vistara_logo.png',
                              height: 30,
                              fit: BoxFit.contain,
                            ),
                            Tooltip(
                              message: 'Reservasi aktif',
                              child: InkWell(
                                borderRadius: BorderRadius.circular(999),
                                onTap: () => context.goNamed('reservations'),
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: AppColors.border,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.confirmation_number_outlined,
                                        size: 19,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    if (activeReservationCount > 0)
                                      Positioned(
                                        right: -1,
                                        top: -1,
                                        child: Container(
                                          width: 18,
                                          height: 18,
                                          alignment: Alignment.center,
                                          decoration: const BoxDecoration(
                                            color: AppColors.primary,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Text(
                                            '$activeReservationCount',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        // Minimalist Airbnb-style elevated search bar
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: AppColors.border),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 12,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: (value) => ref
                                .read(destinationSearchProvider.notifier)
                                .update(value),
                            style: textTheme.bodyLarge?.copyWith(fontSize: 14),
                            decoration: InputDecoration(
                              hintText: 'Cari destinasi, kota, atau wisata...',
                              hintStyle: textTheme.bodyMedium?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              filled: false,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 14,
                              ),
                              prefixIcon: const Padding(
                                padding: EdgeInsets.only(left: 14, right: 8),
                                child: Icon(
                                  Icons.search_rounded,
                                  size: 21,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              prefixIconConstraints: const BoxConstraints(
                                minWidth: 44,
                                minHeight: 24,
                              ),
                              suffixIcon: query.isEmpty
                                  ? null
                                  : IconButton(
                                      tooltip: 'Hapus pencarian',
                                      onPressed: () {
                                        _searchController.clear();
                                        ref
                                            .read(
                                              destinationSearchProvider
                                                  .notifier,
                                            )
                                            .clear();
                                      },
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // 2. Minimalist Underline Category Strip (no clunky pill boxes)
            SliverToBoxAdapter(
              child: Container(
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppColors.border)),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          for (final category in destinationCategories) ...[
                            _CategoryTab(
                              label: category,
                              icon: _categoryIcon(category),
                              selected: selectedCategory == category,
                              onTap: () => ref
                                  .read(destinationCategoryProvider.notifier)
                                  .select(category),
                            ),
                            const SizedBox(width: 26),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // 3. Restrained Editorial Spotlight Section
            if (showFeatured && featured.isNotEmpty)
              SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 22, 20, 14),
                          child: Text(
                            'Pilihan Populer',
                            style: textTheme.titleLarge,
                          ),
                        ),
                        SizedBox(
                          height: 224,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: featured.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 14),
                            itemBuilder: (context, index) {
                              final item = featured[index];
                              return FeaturedDestinationCard(
                                destination: item,
                                isSaved: savedIds.contains(item.id),
                                onTap: () => context.pushNamed(
                                  'destination-detail',
                                  pathParameters: {'id': item.id},
                                ),
                                onToggleSave: () => ref
                                    .read(savedDestinationsProvider.notifier)
                                    .toggle(item.id),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // 4. Clean Section Header
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 26, 20, 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          selectedCategory == 'Semua'
                              ? 'Jelajah Destinasi'
                              : selectedCategory,
                          style: textTheme.titleLarge,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '(${destinations.length})',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // 5. Borderless Photo-First Grid or Minimal Empty State
            if (destinations.isEmpty)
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
                              ? Icons.favorite_border_rounded
                              : Icons.search_off_rounded,
                          size: 36,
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
                            ref
                                .read(destinationSearchProvider.notifier)
                                .clear();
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
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 36),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final width = constraints.maxWidth;
                          final crossAxisCount = width >= 920
                              ? 4
                              : width >= 620
                                  ? 3
                                  : width >= 380
                                      ? 2
                                      : 1;
                          final itemWidth =
                              (width - (crossAxisCount - 1) * 18) /
                                  crossAxisCount;
                          final photoHeight = itemWidth * 3 / 4;
                          final totalHeight = photoHeight + 86;

                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: destinations.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              mainAxisSpacing: 26,
                              crossAxisSpacing: 18,
                              mainAxisExtent: totalHeight,
                            ),
                            itemBuilder: (context, index) {
                              final item = destinations[index];
                              return DestinationCard(
                                destination: item,
                                isSaved: savedIds.contains(item.id),
                                onTap: () => context.pushNamed(
                                  'destination-detail',
                                  pathParameters: {'id': item.id},
                                ),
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
      ),
    );
  }
}

class _CategoryTab extends StatelessWidget {
  const _CategoryTab({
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
    final color = selected ? AppColors.textPrimary : AppColors.textSecondary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.only(top: 6, bottom: 10),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? AppColors.textPrimary : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
