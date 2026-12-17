import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../destinations/domain/destination.dart';

/// Iconic Cinematic Editorial Hero untuk Landing Page Vistara.
/// Menampilkan fotografi destinasi full-bleed interaktif (live switcher),
/// tipografi editorial besar, dan floating search dock dengan satu CTA Terracotta Coral.
class IconicHeroSection extends StatefulWidget {
  const IconicHeroSection({
    required this.featuredDestinations,
    required this.searchController,
    required this.isDesktop,
    required this.isCompactMobile,
    required this.onSubmitSearch,
    required this.onOpenDestination,
    super.key,
  });

  final List<Destination> featuredDestinations;
  final TextEditingController searchController;
  final bool isDesktop;
  final bool isCompactMobile;
  final ValueChanged<String?> onSubmitSearch;
  final ValueChanged<Destination> onOpenDestination;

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

    return Column(
      children: [
        // Main Cinematic Framed Hero Canvas (adaptif minHeight, bebas vertical overflow)
        ClipRRect(
          borderRadius: BorderRadius.circular(isDesktop ? 32 : 24),
          child: Stack(
            children: [
              // 1. Live Cross-Fading Destination Photography
              Positioned.fill(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 550),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: active?.imageUrl != null
                      ? CachedNetworkImage(
                          key: ValueKey(active!.id),
                          imageUrl: active.imageUrl!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                          placeholder: (_, _) =>
                              Container(color: const Color(0xFF18181B)),
                          errorWidget: (_, _, _) =>
                              Container(color: const Color(0xFF18181B)),
                        )
                      : Container(
                          key: const ValueKey('fallback-bg'),
                          color: const Color(0xFF18181B),
                        ),
                ),
              ),

              // 2. Editorial Readability Scrim (bukan gradien pastel)
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.0, 0.42, 1.0],
                      colors: [
                        Color(0x52111111),
                        Color(0x33111111),
                        Color(0xE6111111),
                      ],
                    ),
                  ),
                ),
              ),
              if (isDesktop)
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        stops: [0.0, 0.62, 1.0],
                        colors: [
                          Color(0x99111111),
                          Color(0x26111111),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),

              // 3. Hero Foreground Content
              ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: isDesktop ? 560 : 480,
                ),
                child: Padding(
                  padding: EdgeInsets.all(isDesktop ? 44 : 22),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Bar inside Hero: Eyebrow + Active Destination Spot Link
                      Row(
                        children: [
                          _GlassPill(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const CircleAvatar(
                                  radius: 3.5,
                                  backgroundColor: AppColors.primary,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    'WISATA PILIHAN NUSANTARA',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: isDesktop ? 11.5 : 10.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.2,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isDesktop && active != null) ...[
                            const Spacer(),
                            _GlassPill(
                              onTap: () => widget.onOpenDestination(active),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.location_on_outlined,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${active.name} · ${active.location}',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(
                                    Icons.north_east_rounded,
                                    size: 14,
                                    color: Colors.white70,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),

                      SizedBox(height: isDesktop ? 132 : 96),

                      // Lower Editorial Block: Headline + Subtitle + Search Dock + Switcher
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: isDesktop ? 660 : double.infinity,
                            ),
                            child: Text(
                              'Jelajah Nusantara,\natur kunjunganmu.',
                              style: TextStyle(
                                fontFamily: AppTypography.fontFamily,
                                fontFamilyFallback: AppTypography.fontFallback,
                                fontSize: isDesktop ? 60 : 34,
                                fontWeight: FontWeight.w700,
                                letterSpacing: isDesktop ? -2.2 : -1.1,
                                height: 1.04,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 480),
                            child: Text(
                              'Temukan destinasi alam & budaya terbaik, bandingkan informasi kunjungan, dan pesan tiket rombongan tanpa ribet.',
                              style: TextStyle(
                                fontSize: isDesktop ? 16 : 14,
                                height: 1.55,
                                color: Colors.white.withValues(alpha: 0.84),
                              ),
                            ),
                          ),
                          SizedBox(height: isDesktop ? 28 : 20),

                          // Bottom Row: Floating White Search Dock + Interactive Switcher
                          if (isDesktop)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  flex: 6,
                                  child: _HeroSearchDock(
                                    controller: widget.searchController,
                                    isCompact: false,
                                    onSubmit: () => widget.onSubmitSearch(null),
                                  ),
                                ),
                                if (items.length > 1) ...[
                                  const SizedBox(width: 24),
                                  Flexible(
                                    flex: 5,
                                    child: Align(
                                      alignment: Alignment.bottomRight,
                                      child: _DestinationSwitcherBar(
                                        items: items,
                                        activeIndex: _activeIndex,
                                        onSelect: (index) => setState(
                                          () => _activeIndex = index,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            )
                          else ...[
                            _HeroSearchDock(
                              controller: widget.searchController,
                              isCompact: widget.isCompactMobile,
                              onSubmit: () => widget.onSubmitSearch(null),
                            ),
                            if (items.length > 1) ...[
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 42,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: items.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(width: 8),
                                  itemBuilder: (context, index) {
                                    final item = items[index];
                                    final selected = index == _activeIndex;
                                    return _MobileDestinationChip(
                                      destination: item,
                                      selected: selected,
                                      onTap: () =>
                                          setState(() => _activeIndex = index),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // Quick Discovery Strip right below the Hero Frame
        const SizedBox(height: 18),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            const Text(
              'Populer:',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            for (final q in const ['Labuan Bajo', 'Bromo', 'Bali', 'Bandung'])
              _QuickSearchPill(
                label: q,
                onTap: () => widget.onSubmitSearch(q),
              ),
          ],
        ),
      ],
    );
  }
}

class _GlassPill extends StatelessWidget {
  const _GlassPill({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.34),
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
          ),
          child: child,
        ),
      ),
    );

    if (onTap == null) return Flexible(child: content);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: content,
      ),
    );
  }
}

class _HeroSearchDock extends StatelessWidget {
  const _HeroSearchDock({
    required this.controller,
    required this.isCompact,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final bool isCompact;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(isCompact ? 14 : 18, 6, 6, 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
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
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              onSubmitted: (_) => onSubmit(),
              style: const TextStyle(
                fontSize: 14.5,
                color: AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: isCompact
                    ? 'Cari Bromo, Bali, Dieng...'
                    : 'Mau ke mana? Coba "Bromo", "Bali", atau "Dieng"...',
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
            onPressed: onSubmit,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 44),
              padding: EdgeInsets.symmetric(
                horizontal: isCompact ? 14 : 20,
                vertical: 10,
              ),
            ),
            child: const Text('Mulai Jelajah'),
          ),
        ],
      ),
    );
  }
}

class _DestinationSwitcherBar extends StatelessWidget {
  const _DestinationSwitcherBar({
    required this.items,
    required this.activeIndex,
    required this.onSelect,
  });

  final List<Destination> items;
  final int activeIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.36),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(items.length, (i) {
              final item = items[i];
              final selected = i == activeIndex;
              return Padding(
                padding: EdgeInsets.only(left: i == 0 ? 0 : 8),
                child: Tooltip(
                  message: item.name,
                  child: GestureDetector(
                    onTap: () => onSelect(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      width: selected ? 84 : 56,
                      height: 56,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.25),
                          width: selected ? 2.2 : 1,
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
                              placeholder: (_, _) =>
                                  Container(color: const Color(0xFF27272A)),
                              errorWidget: (_, _, _) =>
                                  Container(color: const Color(0xFF27272A)),
                            )
                          else
                            Container(color: const Color(0xFF27272A)),
                          if (!selected)
                            Container(
                              color: Colors.black.withValues(alpha: 0.35),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _MobileDestinationChip extends StatelessWidget {
  const _MobileDestinationChip({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final Destination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.fromLTRB(6, 5, 12, 5),
        decoration: BoxDecoration(
          color: selected
              ? Colors.white
              : Colors.black.withValues(alpha: 0.42),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(
            color: selected
                ? Colors.white
                : Colors.white.withValues(alpha: 0.22),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipOval(
              child: SizedBox(
                width: 28,
                height: 28,
                child: destination.imageUrl != null
                    ? CachedNetworkImage(
                        imageUrl: destination.imageUrl!,
                        fit: BoxFit.cover,
                      )
                    : Container(color: const Color(0xFF27272A)),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              destination.name,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected ? AppColors.textPrimary : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickSearchPill extends StatelessWidget {
  const _QuickSearchPill({required this.label, required this.onTap});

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
