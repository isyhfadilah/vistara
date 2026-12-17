import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../domain/destination.dart';
import '../providers/destinations_provider.dart';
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
  void initState() {
    super.initState();
    _searchController.text = ref.read(destinationSearchProvider);
  }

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
    final query = ref.watch(destinationSearchProvider);
    final selectedCategory = ref.watch(destinationCategoryProvider);
    final savedIds = ref.watch(savedDestinationsProvider);

    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 820;
    final pageX = AppSpacing.pageX(isDesktop);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: !isDesktop,
        bottom: false,
        child: CustomScrollView(
          slivers: [
            // Mobile-only top logo bar
            if (!isDesktop)
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    pageX,
                    AppSpacing.lg,
                    pageX,
                    AppSpacing.xs,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        onTap: () => context.goNamed('landing'),
                        child: Image.asset(
                          'assets/branding/vistara_logo.png',
                          height: 26,
                          fit: BoxFit.contain,
                        ),
                      ),
                      FilledButton(
                        onPressed: () => context.goNamed('login'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 36),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                        ),
                        child: const Text(
                          'Masuk',
                          style: TextStyle(fontSize: 12.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // 1. Editorial Catalog Header + Search Pill
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSpacing.maxContentWidth,
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      pageX,
                      isDesktop ? AppSpacing.xxxl : AppSpacing.xl,
                      pageX,
                      AppSpacing.xl,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 24,
                              height: 2.5,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 10),
                            const Text(
                              'KATALOG DESTINASI',
                              style: AppTypography.eyebrow,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text.rich(
                          TextSpan(
                            style: AppTypography.displaySection(
                              isDesktop: isDesktop,
                            ),
                            children: [
                              const TextSpan(text: 'Temukan '),
                              TextSpan(
                                text: 'tujuan berikutnya.',
                                style: AppTypography.sectionAccent(
                                  isDesktop: isDesktop,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: Text(
                            'Cari berdasarkan kota atau suasana, simpan destinasi favorit, lalu atur jadwal kunjunganmu.',
                            style: textTheme.bodyMedium?.copyWith(height: 1.55),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),

                        // Warm Search Pill with Terracotta Action Circle
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 640),
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(18, 6, 6, 6),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.search_rounded,
                                  size: 20,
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
                                      fontSize: 14.5,
                                      color: AppColors.textPrimary,
                                    ),
                                    decoration: const InputDecoration(
                                      hintText:
                                          'Cari Bromo, Pulau Padar, Bali, Dieng...',
                                      hintStyle: TextStyle(
                                        fontSize: 14,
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
                                    color: AppColors.primary,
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
                        const SizedBox(height: AppSpacing.md),

                        // Quick Prompt Pills
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: [
                            for (final prompt in _quickPrompts)
                              _PromptChip(
                                label: prompt.label,
                                active:
                                    query.toLowerCase() ==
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

            // 2. Editorial Terracotta Underline Category Tabs + Count
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSpacing.maxContentWidth,
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      pageX,
                      AppSpacing.sm,
                      pageX,
                      AppSpacing.xl,
                    ),
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: AppColors.border),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  for (final category
                                      in destinationCategories) ...[
                                    _UnderlineTab(
                                      label: category,
                                      selected: selectedCategory == category,
                                      onTap: () => ref
                                          .read(
                                            destinationCategoryProvider
                                                .notifier,
                                          )
                                          .select(category),
                                    ),
                                    const SizedBox(width: 24),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          if (isDesktop) ...[
                            const SizedBox(width: AppSpacing.lg),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Text(
                                '${destinations.length} destinasi',
                                style: textTheme.labelSmall,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // 3. Glassmorphism Poster Destination Grid (or Empty State)
            if (destinations.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xxl),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          decoration: const BoxDecoration(
                            color: AppColors.primarySoft,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            selectedCategory == 'Disimpan'
                                ? Icons.bookmark_border_rounded
                                : Icons.search_off_rounded,
                            size: 32,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          selectedCategory == 'Disimpan'
                              ? 'Belum ada destinasi disimpan'
                              : 'Destinasi tidak ditemukan',
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          selectedCategory == 'Disimpan'
                              ? 'Ketuk ikon bookmark pada kartu untuk menyimpannya.'
                              : 'Coba kata kunci lain atau tampilkan semua destinasi.',
                          style: textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.lg),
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
                    constraints: const BoxConstraints(
                      maxWidth: AppSpacing.maxContentWidth,
                    ),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        pageX,
                        AppSpacing.xs,
                        pageX,
                        AppSpacing.xxxl,
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final maxW = constraints.maxWidth;
                          final crossAxisCount = maxW >= 900
                              ? 3
                              : maxW >= 580
                              ? 2
                              : 1;
                          final spacing = isDesktop ? 24.0 : 18.0;
                          final itemWidth =
                              (maxW - (crossAxisCount - 1) * spacing) /
                              crossAxisCount;
                          final cardHeight = (itemWidth * 1.22).clamp(
                            340.0,
                            440.0,
                          );

                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: destinations.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: crossAxisCount,
                                  mainAxisSpacing: 26,
                                  crossAxisSpacing: spacing,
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
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.pill),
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

class _UnderlineTab extends StatelessWidget {
  const _UnderlineTab({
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
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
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
