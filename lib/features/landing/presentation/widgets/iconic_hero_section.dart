import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../destinations/domain/destination.dart';

/// Full-Bleed Edge-to-Edge Cinematic Story Hero (ref: Aman / NatGeo Travel).
/// Navbar transparan melayang langsung di atas fotografi Nusantara layar penuh,
/// tipografi Instrument Serif besar, search bar editorial, dan chapter rail
/// bergaris aktif Terracotta Coral (#D95D39).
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
    final minHeroHeight = isDesktop
        ? widget.viewportHeight.clamp(680.0, 880.0)
        : widget.viewportHeight.clamp(620.0, 780.0);

    return Stack(
      children: [
        // 1. Edge-to-Edge Full-Bleed Nusantara Photography (cinematic fade + subtle zoom-settle)
        Positioned.fill(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 700),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              final scaleAnim = Tween<double>(begin: 1.05, end: 1.0).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutQuart),
              );
              return FadeTransition(
                opacity: animation,
                child: ScaleTransition(scale: scaleAnim, child: child),
              );
            },
            child: active?.imageUrl != null
                ? CachedNetworkImage(
                    key: ValueKey(active!.id),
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
                    key: const ValueKey('fallback-hero'),
                    color: AppColors.darkCanvas,
                  ),
          ),
        ),

        // 2. Dual Editorial Scrim (kiri-ke-kanan + vertikal) agar kontras teks selalu tinggi
        //    sementara sisi kanan fotografi tetap cerah dan hidup.
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.36, 0.72, 1.0],
                colors: [
                  Color(0xB3161311),
                  Color(0x5C161311),
                  Color(0xB8161311),
                  Color(0xF2161311),
                ],
              ),
            ),
          ),
        ),
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                stops: [0.0, 0.55, 1.0],
                colors: [
                  Color(0xB8161311),
                  Color(0x52161311),
                  Color(0x14161311),
                ],
              ),
            ),
          ),
        ),

        // 3. Foreground: Floating Transparent Navbar + Editorial Title + Bottom Chapter Rail
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeroHeight),
          child: SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1220),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    isDesktop ? 40 : 20,
                    isDesktop ? 22 : 14,
                    isDesktop ? 40 : 20,
                    isDesktop ? 36 : 24,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // A. Floating Transparent Editorial Navbar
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
                            const SizedBox(width: 14),
                          ] else ...[
                            _HeroNavLink(
                              label: 'Jelajah',
                              onTap: widget.onExplore,
                            ),
                            const SizedBox(width: 6),
                          ],
                          FilledButton(
                            onPressed: widget.onLogin,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(0, 40),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 10,
                              ),
                            ),
                            child: const Text('Masuk'),
                          ),
                        ],
                      ),

                      SizedBox(height: isDesktop ? 136 : 84),

                      // B. Main Editorial Story Block
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Active Location Coordinate Line with Smooth Switcher + Terracotta Accent Bar
                          if (active != null)
                            InkWell(
                              onTap: () => widget.onOpenDestination(active),
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 300),
                                switchInCurve: Curves.easeOutCubic,
                                transitionBuilder: (child, animation) =>
                                    FadeTransition(
                                      opacity: animation,
                                      child: SlideTransition(
                                        position: Tween<Offset>(
                                          begin: const Offset(0, 0.2),
                                          end: Offset.zero,
                                        ).animate(animation),
                                        child: child,
                                      ),
                                    ),
                                child: Row(
                                  key: ValueKey(active.id),
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 28,
                                      height: 3,
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Flexible(
                                      child: Text(
                                        '${active.location.toUpperCase()}  ·  ${formatRupiah(active.price)}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 1.8,
                                          color: Colors.white,
                                          shadows: [
                                            Shadow(
                                              color: Color(0x99000000),
                                              blurRadius: 10,
                                              offset: Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          const SizedBox(height: 18),

                          // Iconic High-Contrast Editorial Headline
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: isDesktop ? 760 : double.infinity,
                            ),
                            child: Text.rich(
                              TextSpan(
                                style: AppTypography.displayHero(
                                  isDesktop: isDesktop,
                                ).copyWith(
                                  fontWeight: FontWeight.w700,
                                  shadows: const [
                                    Shadow(
                                      color: Color(0x88000000),
                                      blurRadius: 20,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                children: [
                                  const TextSpan(text: 'Jelajah '),
                                  TextSpan(
                                    text: 'Nusantara,',
                                    style: AppTypography.editorialSerif(
                                      size: isDesktop ? 76 : 45,
                                      color: const Color(0xFFFF8559),
                                      italic: true,
                                      height: 1.02,
                                    ).copyWith(
                                      fontWeight: FontWeight.w700,
                                      shadows: const [
                                        Shadow(
                                          color: Color(0x99000000),
                                          blurRadius: 20,
                                          offset: Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const TextSpan(text: '\natur kunjunganmu.'),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 490),
                            child: Text(
                              'Dari puncak kawah berkabut hingga teluk berpasir hangat—temukan destinasi terpilih dan jadwalkan perjalananmu tanpa perantara.',
                              style: TextStyle(
                                fontSize: isDesktop ? 16 : 14.5,
                                height: 1.6,
                                color: Colors.white.withValues(alpha: 0.86),
                              ),
                            ),
                          ),
                          SizedBox(height: isDesktop ? 32 : 24),

                          // Translucent Editorial Search Bar + Heroic Terracotta CTA
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 620),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(
                                  sigmaX: 14,
                                  sigmaY: 14,
                                ),
                                child: Container(
                                  padding: EdgeInsets.fromLTRB(
                                    widget.isCompactMobile ? 14 : 20,
                                    6,
                                    6,
                                    6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.pill,
                                    ),
                                    border: Border.all(
                                      color: Colors.white.withValues(
                                        alpha: 0.28,
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.search_rounded,
                                        size: 20,
                                        color: Colors.white,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: TextField(
                                          controller: widget.searchController,
                                          onSubmitted: (_) =>
                                              widget.onSubmitSearch(null),
                                          style: const TextStyle(
                                            fontSize: 14.5,
                                            color: Colors.white,
                                          ),
                                          cursorColor: Colors.white,
                                          decoration: InputDecoration(
                                            hintText: widget.isCompactMobile
                                                ? 'Cari Bromo, Bali, Padar...'
                                                : 'Cari tujuanmu: Pulau Padar, Bromo, Dieng...',
                                            hintStyle: TextStyle(
                                              fontSize: 14,
                                              color: Colors.white.withValues(
                                                alpha: 0.72,
                                              ),
                                            ),
                                            border: InputBorder.none,
                                            enabledBorder: InputBorder.none,
                                            focusedBorder: InputBorder.none,
                                            filled: false,
                                            isDense: true,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                  vertical: 12,
                                                ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      FilledButton(
                                        onPressed: () =>
                                            widget.onSubmitSearch(null),
                                        style: FilledButton.styleFrom(
                                          backgroundColor: AppColors.primary,
                                          foregroundColor: Colors.white,
                                          minimumSize: const Size(0, 44),
                                          padding: EdgeInsets.symmetric(
                                            horizontal: widget.isCompactMobile
                                                ? 14
                                                : 22,
                                            vertical: 10,
                                          ),
                                        ),
                                        child: const Text('Mulai Jelajah'),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: isDesktop ? 76 : 44),

                      // C. Editorial Full-Width Chapter Switcher Rail (signature NatGeo/Aman feel)
                      if (items.isNotEmpty)
                        if (isDesktop)
                          Row(
                            children: List.generate(items.length, (i) {
                              final item = items[i];
                              final selected = i == _activeIndex;
                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    right: i == items.length - 1 ? 0 : 20,
                                  ),
                                  child: _EditorialChapterTab(
                                    indexLabel: '0${i + 1}',
                                    title: item.name,
                                    subtitle: item.location,
                                    selected: selected,
                                    onTap: () =>
                                        setState(() => _activeIndex = i),
                                  ),
                                ),
                              );
                            }),
                          )
                        else
                          SizedBox(
                            height: 54,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: items.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 18),
                              itemBuilder: (context, i) {
                                final item = items[i];
                                final selected = i == _activeIndex;
                                return SizedBox(
                                  width: 148,
                                  child: _EditorialChapterTab(
                                    indexLabel: '0${i + 1}',
                                    title: item.name,
                                    subtitle: item.location,
                                    selected: selected,
                                    onTap: () =>
                                        setState(() => _activeIndex = i),
                                  ),
                                );
                              },
                            ),
                          ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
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
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
    );
  }
}

class _EditorialChapterTab extends StatefulWidget {
  const _EditorialChapterTab({
    required this.indexLabel,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String indexLabel;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_EditorialChapterTab> createState() => _EditorialChapterTabState();
}

class _EditorialChapterTabState extends State<_EditorialChapterTab> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.selected || _hovered;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedSlide(
          offset: _hovered && !widget.selected
              ? const Offset(0, -0.05)
              : Offset.zero,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                height: widget.selected ? 2.5 : (_hovered ? 1.8 : 1),
                width: double.infinity,
                color: widget.selected
                    ? AppColors.primary
                    : Colors.white.withValues(alpha: _hovered ? 0.65 : 0.28),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text(
                    widget.indexLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                      color: active
                          ? const Color(0xFFFFB499)
                          : Colors.white.withValues(alpha: 0.55),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: widget.selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: active
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.72),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                widget.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  color: Colors.white.withValues(alpha: active ? 0.80 : 0.45),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
