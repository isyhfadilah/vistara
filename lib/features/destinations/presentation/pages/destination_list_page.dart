import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../domain/destination.dart';
import '../providers/destinations_provider.dart';
import '../widgets/mindtrip_destination_card.dart';
import '../widgets/poster_destination_card.dart';

const _quickPrompts = <({String label, String query})>[
  (label: 'Sunrise di Dieng', query: 'Dieng'),
  (label: 'Pantai di Bali', query: 'Bali'),
  (label: 'Kawah Bandung', query: 'Bandung'),
  (label: 'Labuan Bajo', query: 'Labuan Bajo'),
];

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

  void _applyPrompt(String query) {
    _searchController.text = query;
    ref.read(destinationCategoryProvider.notifier).select('Semua');
    ref.read(destinationSearchProvider.notifier).update(query);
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

  @override
  Widget build(BuildContext context) {
    final destinations = ref.watch(filteredDestinationsProvider);
    final allDestinations = ref.watch(destinationsProvider);
    final query = ref.watch(destinationSearchProvider);
    final selectedCategory = ref.watch(destinationCategoryProvider);
    final savedIds = ref.watch(savedDestinationsProvider);

    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 720;
    final showInspirationStrip =
        query.trim().isEmpty && selectedCategory == 'Semua';
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: !isDesktop,
        bottom: false,
        child: CustomScrollView(
          slivers: [
            // Mobile-only minimalist top logo bar (Desktop uses Sticky Top Navbar in UserShell)
            if (!isDesktop)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Image.asset(
                        'assets/branding/vistara_logo.png',
                        height: 28,
                        fit: BoxFit.contain,
                      ),
                      OutlinedButton(
                        onPressed: () => context.goNamed('reservations'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 36),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        child: const Text(
                          'Perjalananku',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // 1. Mindtrip-Style Centered Editorial Hero + Interactive Pill Prompt Bar
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 780),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      isDesktop ? 36 : 24,
                      20,
                      isDesktop ? 24 : 20,
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Jelajah Nusantara,\ndengan caramu.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: isDesktop ? 48 : 32,
                            fontWeight: FontWeight.w700,
                            letterSpacing: isDesktop ? -1.6 : -1.0,
                            height: 1.08,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: Text(
                            'Temukan destinasi pilihan, bandingkan informasi kunjungan, dan buat reservasi dalam hitungan detik.',
                            textAlign: TextAlign.center,
                            style: textTheme.bodyLarge?.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: isDesktop ? 16 : 14.5,
                              height: 1.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),

                        // Signature Mindtrip Pill Command/Search Input
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 640),
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(18, 6, 8, 6),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: AppColors.border),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.06),
                                  blurRadius: 24,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.search_rounded,
                                  size: 21,
                                  color: AppColors.textSecondary,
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
                                      fontSize: 15,
                                      color: AppColors.textPrimary,
                                    ),
                                    decoration: const InputDecoration(
                                      hintText:
                                          'Mau berkunjung ke mana? Misal: Bromo, Bali...',
                                      hintStyle: TextStyle(
                                        fontSize: 14.5,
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
                                const SizedBox(width: 4),
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: const BoxDecoration(
                                    color: AppColors.textPrimary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 18,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Quick Prompt Suggestion Pills (ATM of Mindtrip's starter prompts)
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final prompt in _quickPrompts)
                              _PromptChip(
                                label: prompt.label,
                                active: query.toLowerCase() ==
                                    prompt.query.toLowerCase(),
                                onTap: () => _applyPrompt(prompt.query),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // 2. Horizontal Visual Inspiration Strip (Mindtrip-style curated strip)
            if (showInspirationStrip)
              SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1160),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            isDesktop ? 28 : 20,
                            8,
                            isDesktop ? 28 : 20,
                            14,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Inspirasi Perjalanan',
                                style: textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Destinasi favorit minggu ini',
                                style: textTheme.bodyMedium?.copyWith(
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 290,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: EdgeInsets.symmetric(
                              horizontal: isDesktop ? 28 : 20,
                            ),
                            itemCount: allDestinations.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 16),
                            itemBuilder: (context, index) {
                              final item = allDestinations[index];
                              return MindtripInspirationCard(
                                destination: item,
                                onTap: () => _openDetail(item),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // 3. Curated Catalog Header + Category Filter Pills
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1160),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      isDesktop ? 28 : 20,
                      36,
                      isDesktop ? 28 : 20,
                      18,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              selectedCategory == 'Semua'
                                  ? 'Semua Destinasi'
                                  : 'Destinasi $selectedCategory',
                              style: textTheme.headlineMedium,
                            ),
                            Text(
                              '${destinations.length} tempat',
                              style: textTheme.bodyMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final category in destinationCategories) ...[
                                _CategoryPill(
                                  label: category,
                                  selected: selectedCategory == category,
                                  onTap: () => ref
                                      .read(
                                        destinationCategoryProvider.notifier,
                                      )
                                      .select(category),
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

            // 4. Clean Modular Destination Grid (or Empty State)
            if (destinations.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(36),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          selectedCategory == 'Disimpan'
                              ? Icons.bookmark_border_rounded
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
                      padding: EdgeInsets.fromLTRB(
                        isDesktop ? 28 : 20,
                        4,
                        isDesktop ? 28 : 20,
                        48,
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final maxW = constraints.maxWidth;
                          final crossAxisCount = maxW >= 920
                              ? 3
                              : maxW >= 580
                                  ? 2
                                  : 1;
                          final itemWidth =
                              (maxW - (crossAxisCount - 1) * 24) /
                                  crossAxisCount;
                          final cardHeight =
                              (itemWidth * 1.22).clamp(340.0, 440.0);

                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: destinations.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              mainAxisSpacing: 26,
                              crossAxisSpacing: 24,
                              mainAxisExtent: cardHeight,
                            ),
                            itemBuilder: (context, index) {
                              final item = destinations[index];
                              return PosterDestinationCard(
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
      ),
    );
  }
}

class _PromptChip extends StatelessWidget {
  const _PromptChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? AppColors.primarySoft : AppColors.surfaceSubtle,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.north_east_rounded,
                size: 13,
                color: active ? AppColors.primary : AppColors.textSecondary,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: active ? AppColors.primaryDark : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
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
