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
                constraints: const BoxConstraints(maxWidth: 1160),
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
                            borderRadius: BorderRadius.circular(999),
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
            constraints: const BoxConstraints(maxWidth: 1160),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: isDesktop ? 28 : 20),
              child: Column(
                children: [
                  // 1. Hero Section + Interactive Prompt Search Bar
                  SizedBox(height: isDesktop ? 64 : 36),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 4,
                          backgroundColor: AppColors.primary,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Destinasi & Reservasi Wisata Nusantara',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 800),
                    child: Text(
                      'Jelajah Nusantara,\natur kunjunganmu.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: isDesktop ? 56 : 36,
                        fontWeight: FontWeight.w700,
                        letterSpacing: isDesktop ? -2.0 : -1.2,
                        height: 1.06,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Text(
                      'Temukan destinasi pilihan dari pegunungan hingga pantai, lihat detail lengkapnya, dan jadwalkan kunjunganmu dalam satu aplikasi.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyLarge?.copyWith(
                        fontSize: isDesktop ? 17 : 15,
                        color: AppColors.textSecondary,
                        height: 1.55,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Mindtrip-style Hero Interactive Search Pill
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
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
                            size: 20,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _heroSearchController,
                              onSubmitted: (_) => _submitSearch(),
                              decoration: const InputDecoration(
                                hintText:
                                    'Mau ke mana? Coba "Bromo", "Bali", atau "Dieng"...',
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
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: _submitSearch,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.textPrimary,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(0, 42),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 10,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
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
                      for (final q in const ['Labuan Bajo', 'Bromo', 'Bali', 'Bandung'])
                        ActionChip(
                          label: Text(q),
                          onPressed: () => _submitSearch(q),
                          backgroundColor: AppColors.surfaceSubtle,
                          labelStyle: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: isDesktop ? 48 : 34),

                  // 2. Staggered Hero Photo Collage
                  if (showcase.length >= 3)
                    _HeroPhotoCollage(
                      items: showcase,
                      isDesktop: isDesktop,
                      onTap: (dest) => context.pushNamed(
                        'destination-detail',
                        pathParameters: {'id': dest.id},
                      ),
                    ),

                  SizedBox(height: isDesktop ? 92 : 64),

                  // 3. Interactive Tabbed Product Showcase ("One place for every trip")
                  if (destinations.isNotEmpty)
                    InteractiveShowcaseSection(
                      featured: destinations.first,
                      isDesktop: isDesktop,
                      onExplore: () => context.goNamed('destinations'),
                    ),

                  SizedBox(height: isDesktop ? 96 : 64),

                  // 4. Alternating Feature Split A ("Tailored Discovery")
                  EditorialFeatureSplit(
                    eyebrow: 'KURASI DESTINASI',
                    title: 'Temukan tempat yang pas dengan gayamu.',
                    description:
                        'Dari sunrise di pegunungan hingga pantai eksotis dan desa budaya, semua informasi penting disajikan rapi tanpa iklan yang mengganggu.',
                    highlights: const [
                      'Foto destinasi resolusi tinggi langsung dari pengelola',
                      'Filter cepat berdasarkan kategori & pencarian lokasi',
                      'Simpan destinasi favoritmu untuk rencana berikutnya',
                    ],
                    imageUrl: destinations[1].imageUrl ?? '',
                    isDesktop: isDesktop,
                  ),

                  SizedBox(height: isDesktop ? 84 : 56),

                  // 5. Alternating Feature Split B ("Book & Track in One Place")
                  EditorialFeatureSplit(
                    eyebrow: 'RESERVASI TERPADU',
                    title: 'Jadwalkan kunjungan, pantau status tanpa ribet.',
                    description:
                        'Tidak perlu pindah-pindah aplikasi. Tentukan tanggal kunjungan dan jumlah rombongan langsung dari halaman detail destinasi.',
                    highlights: const [
                      'Validasi jadwal masa depan & kuota 1–100 pengunjung',
                      'Estimasi total biaya tiket dihitung otomatis',
                      'Riwayat & status konfirmasi tersimpan rapi di akunmu',
                    ],
                    imageUrl: destinations[2].imageUrl ?? '',
                    isDesktop: isDesktop,
                    reversed: true,
                  ),

                  SizedBox(height: isDesktop ? 96 : 64),

                  // 6. Curated Guides & Inspiration Strip
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PANDUAN & INSPIRASI',
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Destinasi Pilihan',
                            style: textTheme.headlineMedium,
                          ),
                        ],
                      ),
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
                  SizedBox(
                    height: 290,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: destinations.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 16),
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

                  SizedBox(height: isDesktop ? 96 : 64),

                  // 7. Social Proof / Testimonials
                  TestimonialsSection(isDesktop: isDesktop),

                  SizedBox(height: isDesktop ? 96 : 64),

                  // 8. Interactive FAQ Accordion
                  LandingFaqSection(isDesktop: isDesktop),

                  SizedBox(height: isDesktop ? 96 : 64),

                  // 9. Dark Editorial Closing CTA Banner
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 56 : 24,
                      vertical: isDesktop ? 60 : 38,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF141312),
                      borderRadius: BorderRadius.circular(28),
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
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isDesktop ? 38 : 26,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -1.0,
                            height: 1.12,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Mulai telusuri destinasi favorit dan jadwalkan kunjunganmu bersama Vistara.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.72),
                            fontSize: 15,
                            height: 1.5,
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
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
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

                  SizedBox(height: isDesktop ? 72 : 48),

                  // 10. Multi-Column Minimalist Footer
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
      borderRadius: BorderRadius.circular(24),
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
                  placeholder: (_, __) =>
                      Container(color: AppColors.surfaceSubtle),
                  errorWidget: (_, __, ___) =>
                      Container(color: AppColors.surfaceSubtle),
                ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.45, 1.0],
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
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        destination.location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      destination.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.4,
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
