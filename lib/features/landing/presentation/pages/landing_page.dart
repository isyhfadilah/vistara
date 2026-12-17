import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../destinations/domain/destination.dart';
import '../../../destinations/presentation/providers/destinations_provider.dart';
import '../../../destinations/presentation/widgets/mindtrip_destination_card.dart';
import '../widgets/landing_sections.dart';

class LandingPage extends ConsumerStatefulWidget {
  const LandingPage({super.key});

  @override
  ConsumerState<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends ConsumerState<LandingPage> {
  final _heroSearchController = TextEditingController();

  @override
  void dispose() {
    _heroSearchController.dispose();
    super.dispose();
  }

  void _submitSearch([String? customQuery]) {
    final query = (customQuery ?? _heroSearchController.text).trim();
    ref.read(destinationCategoryProvider.notifier).select('Semua');
    ref.read(destinationSearchProvider.notifier).update(query);
    context.goNamed('destinations');
  }

  @override
  Widget build(BuildContext context) {
    final destinations = ref.watch(destinationsProvider);
    final showcase = destinations.take(3).toList();
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 820;
    final isCompactMobile = width < 420;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(68),
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isDesktop ? 28 : 20,
                  ),
                  child: Row(
                    children: [
                      Image.asset(
                        'assets/branding/vistara_logo.png',
                        height: 28,
                        fit: BoxFit.contain,
                      ),
                      const Spacer(),
                      if (isDesktop) ...[
                        _NavTextLink(
                          label: 'Jelajah',
                          onTap: () => context.goNamed('destinations'),
                        ),
                        _NavTextLink(
                          label: 'Reservasi',
                          onTap: () => context.goNamed('reservations'),
                        ),
                        const SizedBox(width: 12),
                      ] else ...[
                        _NavTextLink(
                          label: 'Jelajah',
                          onTap: () => context.goNamed('destinations'),
                        ),
                        const SizedBox(width: 6),
                      ],
                      FilledButton(
                        onPressed: () => context.goNamed('login'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.textPrimary,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(0, 40),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                        ),
                        child: const Text(
                          'Masuk',
                          style: TextStyle(
                            fontSize: 13.5,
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
        ),
      ),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: isDesktop ? 28 : 20),
              child: Column(
                children: [
                  // 1. Editorial Hero + Floating Search Pill + Quick Prompts
                  SizedBox(height: isDesktop ? 64 : 36),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 3.5,
                          backgroundColor: AppColors.primary,
                        ),
                        SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Katalog & Reservasi Wisata Nusantara',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 780),
                    child: Text(
                      'Jelajah Nusantara,\natur kunjunganmu.',
                      textAlign: TextAlign.center,
                      style: AppTypography.displayHero(isDesktop: isDesktop),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 540),
                    child: Text(
                      'Temukan destinasi pilihan dari pegunungan hingga pantai, bandingkan informasi kunjungan, dan jadwalkan perjalananmu di satu tempat.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyLarge?.copyWith(
                        fontSize: isDesktop ? 16.5 : 14.5,
                        color: AppColors.textSecondary,
                        height: 1.58,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Mindtrip-style Floating Search Pill
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: Container(
                      padding: EdgeInsets.fromLTRB(
                        isCompactMobile ? 14 : 18,
                        6,
                        6,
                        6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(color: AppColors.border),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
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
                              controller: _heroSearchController,
                              onSubmitted: (_) => _submitSearch(),
                              decoration: InputDecoration(
                                hintText: isCompactMobile
                                    ? 'Cari Bromo, Bali, Dieng...'
                                    : 'Mau ke mana? Coba "Bromo", "Bali", atau "Dieng"...',
                                hintStyle: const TextStyle(
                                  fontSize: 14.5,
                                  color: AppColors.textMuted,
                                ),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                filled: false,
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: _submitSearch,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.textPrimary,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(0, 42),
                              padding: EdgeInsets.symmetric(
                                horizontal: isCompactMobile ? 14 : 20,
                                vertical: 10,
                              ),
                            ),
                            child: const Text('Mulai Jelajah'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final q in const [
                        'Labuan Bajo',
                        'Bromo',
                        'Bali',
                        'Bandung',
                      ])
                        _SoftPromptPill(
                          label: q,
                          onTap: () => _submitSearch(q),
                        ),
                    ],
                  ),
                  SizedBox(height: isDesktop ? 48 : 32),

                  // 2. Borderless Staggered Hero Photo Collage
                  if (showcase.length >= 3)
                    _HeroPhotoCollage(
                      items: showcase,
                      isDesktop: isDesktop,
                      onTap: (dest) => context.pushNamed(
                        'destination-detail',
                        pathParameters: {'id': dest.id},
                      ),
                    ),

                  SizedBox(height: isDesktop ? 88 : 56),

                  // 3. Interactive Tabbed Product Showcase
                  if (destinations.isNotEmpty)
                    InteractiveShowcaseSection(
                      featured: destinations.first,
                      isDesktop: isDesktop,
                      onExplore: () => context.goNamed('destinations'),
                    ),

                  SizedBox(height: isDesktop ? 88 : 56),

                  // 4. Destinasi Pilihan — Horizontal Inspiration Strip
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'PANDUAN & INSPIRASI',
                              style: AppTypography.eyebrow,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Destinasi Pilihan',
                              style: textTheme.headlineMedium,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      TextButton(
                        onPressed: () => context.goNamed('destinations'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.textPrimary,
                        ),
                        child: const Text('Lihat Semua →'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (destinations.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 36,
                      ),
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
                            'Belum ada destinasi yang ditampilkan.',
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: () => context.goNamed('destinations'),
                            child: const Text('Buka Katalog'),
                          ),
                        ],
                      ),
                    )
                  else
                    SizedBox(
                      height: 290,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: destinations.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 16),
                        itemBuilder: (context, index) {
                          final item = destinations[index];
                          return MindtripInspirationCard(
                            destination: item,
                            onTap: () => context.pushNamed(
                              'destination-detail',
                              pathParameters: {'id': item.id},
                            ),
                          );
                        },
                      ),
                    ),

                  SizedBox(height: isDesktop ? 88 : 56),

                  // 5. Cara Kerja Singkat (3 Langkah Editorial)
                  HowItWorksSection(isDesktop: isDesktop),

                  SizedBox(height: isDesktop ? 88 : 56),

                  // 6. Dark Editorial Closing CTA Banner
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 56 : 24,
                      vertical: isDesktop ? 58 : 38,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF141312),
                      borderRadius: BorderRadius.circular(AppRadius.container),
                    ),
                    child: Column(
                      children: [
                        Image.asset(
                          'assets/branding/vistara_logo_white.png',
                          height: 30,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Siap untuk perjalanan\nberikutnya?',
                          textAlign: TextAlign.center,
                          style: AppTypography.displaySection(
                            isDesktop: isDesktop,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 460),
                          child: Text(
                            'Mulai telusuri destinasi favorit dan jadwalkan kunjunganmu bersama Vistara.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.72),
                              fontSize: 15,
                              height: 1.55,
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        FilledButton.icon(
                          onPressed: () => context.goNamed('destinations'),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(0, 50),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 28,
                              vertical: 14,
                            ),
                          ),
                          icon: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                          ),
                          iconAlignment: IconAlignment.end,
                          label: const Text('Jelajah Destinasi'),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: isDesktop ? 64 : 44),

                  // Minimalist Footer
                  LandingFooter(
                    isDesktop: isDesktop,
                    onExplore: () => context.goNamed('destinations'),
                    onReservations: () => context.goNamed('reservations'),
                    onLogin: () => context.goNamed('login'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTextLink extends StatelessWidget {
  const _NavTextLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
    );
  }
}

class _SoftPromptPill extends StatelessWidget {
  const _SoftPromptPill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceSubtle,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.north_east_rounded,
                size: 13,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroPhotoCollage extends StatelessWidget {
  const _HeroPhotoCollage({
    required this.items,
    required this.isDesktop,
    required this.onTap,
  });

  final List<Destination> items;
  final bool isDesktop;
  final ValueChanged<Destination> onTap;

  @override
  Widget build(BuildContext context) {
    if (!isDesktop) {
      return SizedBox(
        height: 270,
        child: _ShowcasePhotoCard(
          destination: items[0],
          onTap: () => onTap(items[0]),
        ),
      );
    }

    return SizedBox(
      height: 390,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 5,
            child: _ShowcasePhotoCard(
              destination: items[0],
              onTap: () => onTap(items[0]),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.only(top: 28),
              child: _ShowcasePhotoCard(
                destination: items[1],
                onTap: () => onTap(items[1]),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 28),
              child: _ShowcasePhotoCard(
                destination: items[2],
                onTap: () => onTap(items[2]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShowcasePhotoCard extends StatelessWidget {
  const _ShowcasePhotoCard({
    required this.destination,
    required this.onTap,
  });

  final Destination destination;
  final VoidCallback onTap;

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
                    stops: [0.5, 1.0],
                    colors: [Colors.transparent, Color(0xCC111111)],
                  ),
                ),
              ),
              Positioned(
                left: 18,
                right: 18,
                bottom: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      destination.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      destination.location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.82),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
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
