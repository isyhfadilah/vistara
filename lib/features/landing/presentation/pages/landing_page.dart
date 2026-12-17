import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../destinations/presentation/providers/destinations_provider.dart';
import '../../../destinations/presentation/widgets/mindtrip_destination_card.dart';
import '../widgets/iconic_hero_section.dart';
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
                constraints: const BoxConstraints(maxWidth: 1180),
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
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: isDesktop ? 28 : 16),
              child: Column(
                children: [
                  // 1. Iconic Cinematic Editorial Hero (Interactive Live Switcher + Search Dock)
                  SizedBox(height: isDesktop ? 20 : 14),
                  IconicHeroSection(
                    featuredDestinations: destinations,
                    searchController: _heroSearchController,
                    isDesktop: isDesktop,
                    isCompactMobile: isCompactMobile,
                    onSubmitSearch: _submitSearch,
                    onOpenDestination: (dest) => context.pushNamed(
                      'destination-detail',
                      pathParameters: {'id': dest.id},
                    ),
                  ),

                  SizedBox(height: isDesktop ? 84 : 52),

                  // 2. Interactive Tabbed Product Showcase
                  if (destinations.isNotEmpty)
                    InteractiveShowcaseSection(
                      featured: destinations.first,
                      isDesktop: isDesktop,
                      onExplore: () => context.goNamed('destinations'),
                    ),

                  SizedBox(height: isDesktop ? 84 : 52),

                  // 3. Destinasi Pilihan — Horizontal Inspiration Strip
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

                  SizedBox(height: isDesktop ? 84 : 52),

                  // 4. Cara Kerja Singkat (3 Langkah Editorial)
                  HowItWorksSection(isDesktop: isDesktop),

                  SizedBox(height: isDesktop ? 84 : 52),

                  // 5. Dark Editorial Closing CTA Banner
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

                  // 6. Minimalist Footer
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
