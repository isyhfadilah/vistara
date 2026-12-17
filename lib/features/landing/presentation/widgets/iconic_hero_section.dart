import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../destinations/domain/destination.dart';

/// Travel Sky Blue Primary Hero (#0284C7 -> #1D63ED) + Interactive Destination Photo Stage.
/// Menggabungkan latar biru brand yang segar & kontras tinggi, aksen Sunlit Amber (#F59E0B),
/// pure-white search dock, dan panggung foto destinasi interaktif yang bisa diganti langsung.
class IconicHeroSection extends StatefulWidget {
  const IconicHeroSection({
    required this.featuredDestinations,
    required this.searchController,
    required this.isDesktop,
    required this.isCompactMobile,
    required this.viewportHeight,
    required this.onSubmitSearch,
    required this.onOpenDestination,
    required this.onExplore,
    required this.onReservations,
    required this.onLogin,
    super.key,
  });

  final List<Destination> featuredDestinations;
  final TextEditingController searchController;
  final bool isDesktop;
  final bool isCompactMobile;
  final double viewportHeight;
  final ValueChanged<String?> onSubmitSearch;
  final ValueChanged<Destination> onOpenDestination;
  final VoidCallback onExplore;
  final VoidCallback onReservations;
  final VoidCallback onLogin;

  @override
  State<IconicHeroSection> createState() => _IconicHeroSectionState();
}

class _IconicHeroSectionState extends State<IconicHeroSection> {
  int _activeIndex = 0;

  @override
  Widget build(BuildContext context) {
    final items = widget.featuredDestinations.take(4).toList();
    final active = items.isNotEmpty
        ? items[_activeIndex.clamp(0, items.length - 1)]
        : null;
    final isDesktop = widget.isDesktop;

    final leftContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Sunlit Amber Eyebrow Pill
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 4,
                backgroundColor: AppColors.secondaryLight,
              ),
              SizedBox(width: 8),
              Flexible(
                child: Text(
                  'DESTINASI & RESERVASI WISATA NUSANTARA',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.3,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),

        // Crisp Modern Headline with Sunlit Amber Accent
        Text.rich(
          TextSpan(
            style: TextStyle(
              fontFamily: AppTypography.fontFamily,
              fontFamilyFallback: AppTypography.fontFallback,
              fontSize: isDesktop ? 56 : 34,
              fontWeight: FontWeight.w800,
              letterSpacing: isDesktop ? -1.8 : -1.0,
              height: 1.07,
              color: Colors.white,
            ),
            children: const [
              TextSpan(text: 'Jelajah '),
              TextSpan(
                text: 'Nusantara,',
                style: TextStyle(color: AppColors.secondaryLight),
              ),
              TextSpan(text: '\natur kunjunganmu.'),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Text(
            'Temukan destinasi pilihan dari pegunungan hingga pantai, bandingkan harga tiket transparan, dan jadwalkan kunjunganmu dalam satu aplikasi.',
            style: TextStyle(
              fontSize: isDesktop ? 15.5 : 14,
              height: 1.6,
              color: Colors.white.withValues(alpha: 0.90),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),

        // Pure-White Elevated Search Dock + Sunlit Amber / Sky Blue CTA
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 580),
          child: Container(
            padding: EdgeInsets.fromLTRB(
              widget.isCompactMobile ? 14 : 18,
              6,
              6,
              6,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              boxShadow: [
                BoxShadow(
                  color: AppColors.darkCanvas.withValues(alpha: 0.22),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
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
                    controller: widget.searchController,
                    onSubmitted: (_) => widget.onSubmitSearch(null),
                    style: const TextStyle(
                      fontSize: 14.5,
                      color: AppColors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: widget.isCompactMobile
                          ? 'Cari Bromo, Bali, Padar...'
                          : 'Mau ke mana? Coba Pulau Padar, Bromo, Dieng...',
                      hintStyle: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textMuted,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () => widget.onSubmitSearch(null),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    foregroundColor: AppColors.darkCanvas,
                    minimumSize: const Size(0, 44),
                    padding: EdgeInsets.symmetric(
                      horizontal: widget.isCompactMobile ? 14 : 20,
                      vertical: 10,
                    ),
                  ),
                  child: const Text(
                    'Mulai Jelajah',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Quick Search Pills on Blue
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final q in const ['Labuan Bajo', 'Bromo', 'Bali', 'Bandung'])
              _HeroQuickPill(
                label: q,
                onTap: () => widget.onSubmitSearch(q),
              ),
          ],
        ),
      ],
    );

    final interactivePhotoStage = active == null
        ? const SizedBox.shrink()
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Main Interactive Photo Card
              GestureDetector(
                onTap: () => widget.onOpenDestination(active),
                child: Container(
                  height: isDesktop ? 370 : 260,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.32),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.darkCanvas.withValues(alpha: 0.30),
                        blurRadius: 32,
                        offset: const Offset(0, 16),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 520),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        child: active.imageUrl != null
                            ? CachedNetworkImage(
                                key: ValueKey('stage-${active.id}'),
                                imageUrl: active.imageUrl!,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: double.infinity,
                                placeholder: (_, _) =>
                                    Container(color: AppColors.darkCanvas),
                                errorWidget: (_, _, _) =>
                                    Container(color: AppColors.darkCanvas),
                              )
                            : Container(
                                key: const ValueKey('stage-fallback'),
                                color: AppColors.darkCanvas,
                              ),
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: [0.0, 0.52, 1.0],
                            colors: [
                              Color(0x2E0B1324),
                              Colors.transparent,
                              Color(0xB80B1324),
                            ],
                          ),
                        ),
                      ),
                      // Top-left active destination badge
                      Positioned(
                        top: AppSpacing.md,
                        left: AppSpacing.md,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.darkCanvas.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.24),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.location_on_rounded,
                                size: 13,
                                color: AppColors.secondaryLight,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                active.location,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Bottom Glassmorphism Destination Dock
                      Positioned(
                        left: AppSpacing.md,
                        right: AppSpacing.md,
                        bottom: AppSpacing.md,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                            child: Container(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.lg,
                                AppSpacing.md,
                                AppSpacing.md,
                                AppSpacing.md,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.darkCanvas.withValues(
                                  alpha: 0.42,
                                ),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md,
                                ),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.28),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          active.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: -0.3,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${formatRupiah(active.price)} / orang',
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.secondaryLight,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: const BoxDecoration(
                                      color: AppColors.secondary,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 18,
                                      color: AppColors.darkCanvas,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Interactive Thumbnail Switcher Row
              SizedBox(
                height: 62,
                child: Row(
                  children: List.generate(items.length, (i) {
                    final item = items[i];
                    final selected = i == _activeIndex;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(left: i == 0 ? 0 : 10),
                        child: Tooltip(
                          message: item.name,
                          child: GestureDetector(
                            onTap: () => setState(() => _activeIndex = i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutCubic,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.sm,
                                ),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.secondaryLight
                                      : Colors.white.withValues(alpha: 0.28),
                                  width: selected ? 2.5 : 1,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  if (item.imageUrl != null)
                                    CachedNetworkImage(
                                      imageUrl: item.imageUrl!,
                                      fit: BoxFit.cover,
                                      placeholder: (_, _) => Container(
                                        color: AppColors.darkCanvas,
                                      ),
                                      errorWidget: (_, _, _) => Container(
                                        color: AppColors.darkCanvas,
                                      ),
                                    )
                                  else
                                    Container(color: AppColors.darkCanvas),
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 220),
                                    color: Colors.black.withValues(
                                      alpha: selected ? 0.0 : 0.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          );

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryGradientEnd],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Stack(
        children: [
          // Subtle ambient sunlight & ocean circles (clean depth, bukan gradien pastel generik)
          Positioned(
            top: -80,
            right: -60,
            child: IgnorePointer(
              child: Container(
                width: 340,
                height: 340,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.07),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -100,
            left: -80,
            child: IgnorePointer(
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.secondaryLight.withValues(alpha: 0.08),
                ),
              ),
            ),
          ),

          SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.maxContentWidth,
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.pageX(isDesktop),
                    isDesktop ? AppSpacing.xl : AppSpacing.lg,
                    AppSpacing.pageX(isDesktop),
                    isDesktop ? AppSpacing.xxxl + 8 : AppSpacing.xxl,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // A. Clean Floating Navbar on Primary Blue
                      Row(
                        children: [
                          Image.asset(
                            'assets/branding/vistara_logo_white.png',
                            height: isDesktop ? 30 : 26,
                            fit: BoxFit.contain,
                          ),
                          const Spacer(),
                          if (isDesktop) ...[
                            _HeroNavLink(
                              label: 'Jelajah',
                              onTap: widget.onExplore,
                            ),
                            _HeroNavLink(
                              label: 'Reservasi',
                              onTap: widget.onReservations,
                            ),
                            const SizedBox(width: AppSpacing.md),
                          ] else ...[
                            _HeroNavLink(
                              label: 'Jelajah',
                              onTap: widget.onExplore,
                            ),
                            const SizedBox(width: 4),
                          ],
                          FilledButton(
                            onPressed: widget.onLogin,
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppColors.primaryDark,
                              minimumSize: const Size(0, 40),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 10,
                              ),
                            ),
                            child: const Text(
                              'Masuk',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: isDesktop ? 52 : 28),

                      // B. Split Hero Body: Left Copy & Search | Right Interactive Photo Stage
                      if (isDesktop)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(flex: 6, child: leftContent),
                            const SizedBox(width: 44),
                            Expanded(flex: 5, child: interactivePhotoStage),
                          ],
                        )
                      else
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            leftContent,
                            const SizedBox(height: AppSpacing.xxl),
                            interactivePhotoStage,
                          ],
                        ),
                    ],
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

class _HeroNavLink extends StatelessWidget {
  const _HeroNavLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _HeroQuickPill extends StatelessWidget {
  const _HeroQuickPill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.north_east_rounded,
                size: 13,
                color: AppColors.secondaryLight,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
