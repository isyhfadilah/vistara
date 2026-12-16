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
        'Semua' => Icons.auto_awesome_outlined,
        'Gunung' => Icons.terrain_outlined,
        'Pantai' => Icons.waves_rounded,
        'Budaya' => Icons.temple_hindu_outlined,
        'Disimpan' => Icons.favorite_outline_rounded,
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
      body: CustomScrollView(
        slivers: [
          // 1. Warm Airy Editorial Header + Floating Search Pill
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFFDF2EC),
                    AppColors.background,
                  ],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1080),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Top Bar: Brand Wordmark + Active Reservation Pill
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Image.asset(
                                'assets/branding/vistara_logo.png',
                                height: 34,
                                fit: BoxFit.contain,
                              ),
                              Material(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(999),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(999),
                                  onTap: () => context.goNamed('reservations'),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: AppColors.border,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.confirmation_number_outlined,
                                          size: 16,
                                          color: AppColors.primary,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          '$activeReservationCount Aktif',
                                          style: textTheme.labelSmall?.copyWith(
                                            color: AppColors.textPrimary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Mau jelajah ke mana\nminggu ini?',
                            style: textTheme.headlineLarge?.copyWith(
                              fontSize: 30,
                              height: 1.18,
                              letterSpacing: -0.7,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Temukan destinasi pilihan Nusantara dan atur jadwal kunjunganmu dengan praktis.',
                            style: textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 20),
                          // Floating Elevated Pill Search Bar
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: AppColors.border),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.textPrimary
                                      .withValues(alpha: 0.06),
                                  blurRadius: 18,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: TextField(
                              controller: _searchController,
                              onChanged: (value) => ref
                                  .read(destinationSearchProvider.notifier)
                                  .update(value),
                              decoration: InputDecoration(
                                hintText: 'Cari pantai, gunung, atau kota...',
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                filled: false,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 16,
                                ),
                                prefixIcon: Padding(
                                  padding: const EdgeInsets.only(
                                    left: 8,
                                    right: 6,
                                  ),
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: const BoxDecoration(
                                      color: AppColors.primarySoft,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.search_rounded,
                                      size: 20,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                                prefixIconConstraints: const BoxConstraints(
                                  minWidth: 52,
                                  minHeight: 36,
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
                                          size: 20,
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
            ),
          ),

          // 2. Horizontal Category Mood Pills
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1080),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: Row(
                    children: [
                      for (final category in destinationCategories) ...[
                        _CategoryPill(
                          label: category,
                          icon: _categoryIcon(category),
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

          // 3. Editorial Spotlight Section (Pilihan Populer)
          if (showFeatured && featured.isNotEmpty)
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Pilihan Populer',
                              style: textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'Geser untuk lihat →',
                              style: textTheme.labelSmall?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 248,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                          itemCount: featured.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 16),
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

          // 4. Section Header: Jelajah Destinasi
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1080),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        selectedCategory == 'Semua'
                            ? 'Jelajah Destinasi'
                            : 'Destinasi $selectedCategory',
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceSubtle,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${destinations.length} tempat',
                          style: textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 5. Destination Grid or Empty State
          if (destinations.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: const BoxDecoration(
                          color: AppColors.primarySoft,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          selectedCategory == 'Disimpan'
                              ? Icons.favorite_border_rounded
                              : Icons.search_off_rounded,
                          size: 36,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        selectedCategory == 'Disimpan'
                            ? 'Belum ada destinasi disimpan'
                            : 'Destinasi tidak ditemukan',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        selectedCategory == 'Disimpan'
                            ? 'Ketuk ikon hati pada kartu destinasi untuk menyimpannya di sini.'
                            : 'Coba kata kunci lain atau lihat semua destinasi tersedia.',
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
                        child: const Text('Lihat Semua Destinasi'),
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
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.maxWidth;
                        final crossAxisCount = width >= 860
                            ? 3
                            : width >= 540
                                ? 2
                                : 1;
                        final cardHeight = crossAxisCount == 1 ? 378.0 : 352.0;

                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: destinations.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount,
                            mainAxisSpacing: 18,
                            crossAxisSpacing: 18,
                            mainAxisExtent: cardHeight,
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
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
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
      color: selected ? AppColors.primary : AppColors.surface,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? Colors.white : AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: selected ? Colors.white : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
