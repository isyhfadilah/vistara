import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../destinations/domain/destination.dart';
import '../../../destinations/presentation/providers/destinations_provider.dart';
import '../../../destinations/presentation/widgets/mindtrip_destination_card.dart';

class LandingPage extends ConsumerWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                      TextButton(
                        onPressed: () => context.goNamed('destinations'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.textPrimary,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                        ),
                        child: const Text(
                          'Jelajah',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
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
                  // 1. Mindtrip-Style Centered Editorial Hero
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
                    constraints: const BoxConstraints(maxWidth: 780),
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
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      FilledButton.icon(
                        onPressed: () => context.goNamed('destinations'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.textPrimary,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(0, 50),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 26,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                        iconAlignment: IconAlignment.end,
                        label: const Text('Mulai Jelajah'),
                      ),
                      OutlinedButton(
                        onPressed: () => context.goNamed('login'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 50),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        child: const Text('Masuk Akun'),
                      ),
                    ],
                  ),
                  SizedBox(height: isDesktop ? 52 : 36),

                  // 2. Staggered Visual Showcase Collage (Mindtrip-style photo story)
                  if (showcase.length >= 3)
                    _HeroPhotoCollage(
                      items: showcase,
                      isDesktop: isDesktop,
                      onTap: (dest) => context.pushNamed(
                        'destination-detail',
                        pathParameters: {'id': dest.id},
                      ),
                    ),

                  SizedBox(height: isDesktop ? 84 : 56),

                  // 3. How It Works — 3 Clean Modular Step Cards
                  Text(
                    'CARA KERJA',
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Dari inspirasi sampai reservasi,\nsemua serba ringkas.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: isDesktop ? 34 : 26,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.9,
                      height: 1.15,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 32),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final wide = constraints.maxWidth >= 740;
                      const cards = [
                        _FeatureStepCard(
                          step: '01',
                          icon: Icons.explore_outlined,
                          title: 'Pilih Destinasi',
                          description:
                              'Jelajahi katalog wisata Nusantara lengkap dengan foto, lokasi, dan harga tiket transparan.',
                        ),
                        _FeatureStepCard(
                          step: '02',
                          icon: Icons.calendar_month_outlined,
                          title: 'Atur Jadwal & Jumlah',
                          description:
                              'Tentukan tanggal kunjungan serta jumlah pengunjung dengan estimasi biaya otomatis.',
                        ),
                        _FeatureStepCard(
                          step: '03',
                          icon: Icons.confirmation_number_outlined,
                          title: 'Pantau Status',
                          description:
                              'Lihat seluruh riwayat dan status konfirmasi reservasimu dengan rapi di satu tempat.',
                        ),
                      ];

                      if (wide) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: cards[0]),
                            const SizedBox(width: 18),
                            Expanded(child: cards[1]),
                            const SizedBox(width: 18),
                            Expanded(child: cards[2]),
                          ],
                        );
                      }

                      return Column(
                        children: [
                          cards[0],
                          const SizedBox(height: 14),
                          cards[1],
                          const SizedBox(height: 14),
                          cards[2],
                        ],
                      );
                    },
                  ),

                  SizedBox(height: isDesktop ? 80 : 56),

                  // 4. Preview Destinasi Pilihan Strip
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Destinasi Pilihan',
                        style: textTheme.headlineMedium,
                      ),
                      TextButton(
                        onPressed: () => context.goNamed('destinations'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary,
                        ),
                        child: const Text('Lihat Semua →'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 280,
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

                  SizedBox(height: isDesktop ? 80 : 56),

                  // 5. Dark Editorial Closing CTA Banner
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 56 : 24,
                      vertical: isDesktop ? 56 : 36,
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
                            fontSize: isDesktop ? 36 : 26,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.9,
                            height: 1.12,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Mulai telusuri destinasi favorit dan jadwalkan kunjunganmu bersama Vistara.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.72),
                            fontSize: 14.5,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 26),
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

                  // 6. Clean Minimal Footer
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Text(
                      '© 2026 Vistara · Mobile Community Solution (Kelompok 4)',
                      textAlign: TextAlign.center,
                      style: textTheme.labelSmall,
                    ),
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
        height: 280,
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

class _FeatureStepCard extends StatelessWidget {
  const _FeatureStepCard({
    required this.step,
    required this.icon,
    required this.title,
    required this.description,
  });

  final String step;
  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 21, color: AppColors.textPrimary),
              ),
              Text(
                step,
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: textTheme.bodyMedium?.copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }
}
