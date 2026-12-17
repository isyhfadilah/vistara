import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../destinations/domain/destination.dart';

/// Travel Sky Blue Primary Hero (#0284C7 -> #1D63ED) + Interactive Fanned Card Deck.
/// Lebih luwes dan organik:
/// - Tumpukan kartu destinasi miring halus yang bisa diklik langsung untuk maju ke depan
/// - Transisi bawah berbentuk gelombang laut halus (bukan kotak kaku)
/// - Pure-white search dock + aksen Sunlit Amber (#F59E0B).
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

  void _step(int delta, int count) {
    if (count <= 1) return;
    setState(() => _activeIndex = (_activeIndex + delta + count) % count);
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.featuredDestinations;
    final isDesktop = widget.isDesktop;

    final heroHeaderContent = Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: Text.rich(
            TextSpan(
              style: TextStyle(
                fontFamily: AppTypography.fontFamily,
                fontFamilyFallback: AppTypography.fontFallback,
                fontSize: isDesktop ? 58 : 34,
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
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Text(
            'Temukan destinasi pilihan dari pegunungan hingga pantai, bandingkan harga tiket transparan, dan jadwalkan kunjunganmu dalam satu aplikasi.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isDesktop ? 16 : 14,
              height: 1.6,
              color: Colors.white.withValues(alpha: 0.90),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),

        // Pure-White Elevated Search Dock + Travel Sky Blue CTA
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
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
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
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

        Wrap(
          alignment: WrapAlignment.center,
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

    final fannedCardDeck = items.isEmpty
        ? const SizedBox.shrink()
        : _FannedDestinationDeck(
            items: items,
            activeIndex: _activeIndex.clamp(0, items.length - 1),
            isDesktop: isDesktop,
            onSelect: (index) => setState(() => _activeIndex = index),
            onPrev: () => _step(-1, items.length),
            onNext: () => _step(1, items.length),
            onOpenDestination: widget.onOpenDestination,
          );

    return ClipPath(
      clipper: _SoftOceanWaveClipper(),
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primary, AppColors.primaryGradientEnd],
          ),
        ),
        child: Stack(
          children: [
            // Soft ambient organic glow circles
            Positioned(
              top: -90,
              right: -70,
              child: IgnorePointer(
                child: Container(
                  width: 380,
                  height: 380,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.07),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -60,
              left: -80,
              child: IgnorePointer(
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.secondaryLight.withValues(alpha: 0.09),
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
                      isDesktop ? AppSpacing.lg : AppSpacing.lg,
                      AppSpacing.pageX(isDesktop),
                      isDesktop ? 64 : 56,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Floating Navbar on Primary Blue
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

                        SizedBox(height: isDesktop ? 28 : 24),

                        // Vertical Centered Hero Body (baik Desktop maupun Mobile)
                        heroHeaderContent,
                        SizedBox(height: isDesktop ? 32 : 26),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: isDesktop ? 1160 : double.infinity,
                          ),
                          child: fannedCardDeck,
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
    );
  }
}

/// Interactive Fanned Travel Card Deck:
/// Menampilkan 3 kartu berlapis miring halus; klik kartu di belakang untuk memutarnya
/// ke depan, atau klik kartu depan untuk membuka detail destinasi.
class _FannedDestinationDeck extends StatelessWidget {
  const _FannedDestinationDeck({
    required this.items,
    required this.activeIndex,
    required this.isDesktop,
    required this.onSelect,
    required this.onPrev,
    required this.onNext,
    required this.onOpenDestination,
  });

  final List<Destination> items;
  final int activeIndex;
  final bool isDesktop;
  final ValueChanged<int> onSelect;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final ValueChanged<Destination> onOpenDestination;

  @override
  Widget build(BuildContext context) {
    final count = items.length;
    final prev2Index = (activeIndex - 2 + count) % count;
    final next2Index = (activeIndex + 2) % count;
    final prevIndex = (activeIndex - 1 + count) % count;
    final nextIndex = (activeIndex + 1) % count;
    final deckHeight = isDesktop ? 340.0 : 280.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: deckHeight,
          width: double.infinity,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              // Far-Left Peeking Card (desktop 5-card panoramic fan)
              if (isDesktop && count >= 5)
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 350,
                      vertical: 18,
                    ),
                    child: Transform.translate(
                      offset: const Offset(-345, 22),
                      child: Transform.rotate(
                        angle: -0.095,
                        child: Transform.scale(
                          scale: 0.80,
                          child: _DeckCardItem(
                            destination: items[prev2Index],
                            isFront: false,
                            onTap: () => onSelect(prev2Index),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

              // Far-Right Peeking Card (desktop 5-card panoramic fan)
              if (isDesktop && count >= 5)
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 350,
                      vertical: 18,
                    ),
                    child: Transform.translate(
                      offset: const Offset(345, 22),
                      child: Transform.rotate(
                        angle: 0.095,
                        child: Transform.scale(
                          scale: 0.80,
                          child: _DeckCardItem(
                            destination: items[next2Index],
                            isFront: false,
                            onTap: () => onSelect(next2Index),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

              // Near-Left Peeking Card
              if (count >= 3)
                Positioned.fill(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 330 : 22,
                      vertical: 14,
                    ),
                    child: Transform.translate(
                      offset: Offset(isDesktop ? -195 : -22, 10),
                      child: Transform.rotate(
                        angle: isDesktop ? -0.05 : -0.075,
                        child: Transform.scale(
                          scale: 0.90,
                          child: _DeckCardItem(
                            destination: items[prevIndex],
                            isFront: false,
                            onTap: () => onSelect(prevIndex),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

              // Near-Right Peeking Card
              if (count >= 2)
                Positioned.fill(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 330 : 22,
                      vertical: 14,
                    ),
                    child: Transform.translate(
                      offset: Offset(isDesktop ? 195 : 24, 10),
                      child: Transform.rotate(
                        angle: isDesktop ? 0.05 : 0.08,
                        child: Transform.scale(
                          scale: 0.90,
                          child: _DeckCardItem(
                            destination: items[nextIndex],
                            isFront: false,
                            onTap: () => onSelect(nextIndex),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

              // Active Front Card
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isDesktop ? 310 : 18,
                    vertical: 4,
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 380),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, anim) {
                      final scale = Tween<double>(begin: 0.94, end: 1.0)
                          .animate(anim);
                      return FadeTransition(
                        opacity: anim,
                        child: ScaleTransition(scale: scale, child: child),
                      );
                    },
                    child: _DeckCardItem(
                      key: ValueKey('front-${items[activeIndex].id}'),
                      destination: items[activeIndex],
                      isFront: true,
                      onTap: () => onOpenDestination(items[activeIndex]),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Minimalist Tactile Deck Controls (Prev · Pill Dots · Next)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _DeckArrowButton(
              icon: Icons.chevron_left_rounded,
              tooltip: 'Sebelumnya',
              onTap: onPrev,
            ),
            const SizedBox(width: AppSpacing.md),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(count, (i) {
                final active = i == activeIndex;
                return GestureDetector(
                  onTap: () => onSelect(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOutCubic,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 24 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: active
                          ? AppColors.secondaryLight
                          : Colors.white.withValues(alpha: 0.36),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(width: AppSpacing.md),
            _DeckArrowButton(
              icon: Icons.chevron_right_rounded,
              tooltip: 'Berikutnya',
              onTap: onNext,
            ),
          ],
        ),
      ],
    );
  }
}

class _DeckCardItem extends StatelessWidget {
  const _DeckCardItem({
    required this.destination,
    required this.isFront,
    required this.onTap,
    super.key,
  });

  final Destination destination;
  final bool isFront;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: [
            BoxShadow(
              color: AppColors.darkCanvas.withValues(
                alpha: isFront ? 0.30 : 0.16,
              ),
              blurRadius: isFront ? 28 : 16,
              offset: Offset(0, isFront ? 14 : 8),
            ),
          ],
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: Colors.white.withValues(alpha: isFront ? 0.55 : 0.28),
            width: isFront ? 1.5 : 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: Stack(
            fit: StackFit.expand,
            children: [
            if (destination.imageUrl != null)
              CachedNetworkImage(
                imageUrl: destination.imageUrl!,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.medium,
                placeholder: (_, _) => Container(color: AppColors.darkCanvas),
                errorWidget: (_, _, _) =>
                    Container(color: AppColors.darkCanvas),
              )
            else
              Container(color: AppColors.darkCanvas),
            if (!isFront)
              Container(color: AppColors.darkCanvas.withValues(alpha: 0.28))
            else ...[
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.0, 0.5, 1.0],
                    colors: [
                      Color(0x2E0B1324),
                      Colors.transparent,
                      Color(0xB80B1324),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: AppSpacing.md,
                left: AppSpacing.md,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.darkCanvas.withValues(alpha: 0.56),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.25),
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
                        destination.location,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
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
                        color: AppColors.darkCanvas.withValues(alpha: 0.44),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.28),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  destination.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 17.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.3,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${formatRupiah(destination.price)} / orang',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white.withValues(alpha: 0.88),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.25),
                              ),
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
                ),
              ),
            ],
          ],
          ),
        ),
      ),
    );
  }
}

class _DeckArrowButton extends StatelessWidget {
  const _DeckArrowButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withValues(alpha: 0.16),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(icon, size: 22, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

class _SoftOceanWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()
      ..lineTo(0, size.height - 34)
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height + 10,
        size.width * 0.62,
        size.height - 20,
      )
      ..quadraticBezierTo(
        size.width * 0.84,
        size.height - 38,
        size.width,
        size.height - 14,
      )
      ..lineTo(size.width, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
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
