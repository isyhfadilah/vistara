import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../domain/destination.dart';

/// Full-bleed cinematic magazine hero dengan floating glass search bar.
class ImmersiveHeroHeader extends StatefulWidget {
  const ImmersiveHeroHeader({
    required this.featured,
    required this.activeReservationCount,
    required this.searchController,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onTapReservations,
    required this.onTapDestination,
    super.key,
  });

  final List<Destination> featured;
  final int activeReservationCount;
  final TextEditingController searchController;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onTapReservations;
  final ValueChanged<Destination> onTapDestination;

  @override
  State<ImmersiveHeroHeader> createState() => _ImmersiveHeroHeaderState();
}

class _ImmersiveHeroHeaderState extends State<ImmersiveHeroHeader> {
  final _pageController = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.featured;
    final activeItem =
        items.isNotEmpty ? items[_currentIndex % items.length] : null;

    return SizedBox(
      height: 452,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // 1. Full-bleed Cinematic Hero Photo Carousel
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            bottom: 28,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(32),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (items.isNotEmpty)
                    PageView.builder(
                      controller: _pageController,
                      itemCount: items.length,
                      onPageChanged: (index) {
                        setState(() => _currentIndex = index);
                      },
                      itemBuilder: (context, index) {
                        final dest = items[index];
                        return GestureDetector(
                          onTap: () => widget.onTapDestination(dest),
                          child: dest.imageUrl != null
                              ? CachedNetworkImage(
                                  imageUrl: dest.imageUrl!,
                                  fit: BoxFit.cover,
                                  placeholder: (_, __) => Container(
                                    color: const Color(0xFF1C1917),
                                  ),
                                  errorWidget: (_, __, ___) => Container(
                                    color: const Color(0xFF1C1917),
                                  ),
                                )
                              : Container(color: const Color(0xFF1C1917)),
                        );
                      },
                    ),
                  // Cinematic top + bottom editorial scrim
                  const IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0.0, 0.32, 0.62, 1.0],
                          colors: [
                            Color(0x990C0A09),
                            Color(0x140C0A09),
                            Color(0x400C0A09),
                            Color(0xE60C0A09),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Top Overlay Bar: White Vistara Wordmark + Frosted Reservations Pill
                  SafeArea(
                    bottom: false,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1120),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Image.asset(
                                    'assets/branding/vistara_logo_white.png',
                                    height: 30,
                                    fit: BoxFit.contain,
                                  ),
                                  _FrostedReservationPill(
                                    count: widget.activeReservationCount,
                                    onTap: widget.onTapReservations,
                                  ),
                                ],
                              ),
                              const Spacer(),
                              // Editorial Hero Content
                              if (activeItem != null) ...[
                                Row(
                                  children: [
                                    Container(
                                      width: 7,
                                      height: 7,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFFBBF24),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'PILIHAN EDITOR · ${activeItem.location.toUpperCase()}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Colors.white
                                              .withValues(alpha: 0.86),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 1.4,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  activeItem.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 34,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -1.1,
                                    height: 1.08,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 520),
                                  child: Text(
                                    activeItem.description,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: 0.82),
                                      fontSize: 13.5,
                                      height: 1.45,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    FilledButton.icon(
                                      onPressed: () =>
                                          widget.onTapDestination(activeItem),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: Colors.white,
                                        foregroundColor: AppColors.textPrimary,
                                        minimumSize: const Size(0, 42),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 18,
                                          vertical: 10,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                      ),
                                      icon: const Icon(
                                        Icons.arrow_outward_rounded,
                                        size: 16,
                                      ),
                                      label: Text(
                                        'Jelajahi · ${formatRupiah(activeItem.price)}',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    // Minimal editorial slide indicator bars
                                    if (items.length > 1)
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: List.generate(
                                          items.length,
                                          (i) {
                                            final active = i == _currentIndex;
                                            return GestureDetector(
                                              onTap: () => _pageController
                                                  .animateToPage(
                                                i,
                                                duration: const Duration(
                                                  milliseconds: 350,
                                                ),
                                                curve: Curves.easeOutCubic,
                                              ),
                                              child: AnimatedContainer(
                                                duration: const Duration(
                                                  milliseconds: 220,
                                                ),
                                                margin: const EdgeInsets.only(
                                                  left: 6,
                                                ),
                                                width: active ? 24 : 8,
                                                height: 5,
                                                decoration: BoxDecoration(
                                                  color: active
                                                      ? Colors.white
                                                      : Colors.white.withValues(
                                                          alpha: 0.38,
                                                        ),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                    999,
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                              const SizedBox(height: 46),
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

          // 2. Floating Glass / Elevated Search Bar Overlapping Hero Edge
          Positioned(
            left: 20,
            right: 20,
            bottom: 0,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Container(
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.border),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: widget.searchController,
                    onChanged: widget.onSearchChanged,
                    style: const TextStyle(
                      fontSize: 14.5,
                      color: AppColors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Cari destinasi, pulau, atau gunung...',
                      hintStyle: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      prefixIcon: const Padding(
                        padding: EdgeInsets.only(left: 16, right: 8),
                        child: Icon(
                          Icons.search_rounded,
                          size: 22,
                          color: AppColors.primary,
                        ),
                      ),
                      prefixIconConstraints: const BoxConstraints(
                        minWidth: 46,
                        minHeight: 24,
                      ),
                      suffixIcon: widget.searchQuery.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Hapus pencarian',
                              onPressed: widget.onClearSearch,
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 19,
                                color: AppColors.textSecondary,
                              ),
                            ),
                    ),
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

class _FrostedReservationPill extends StatelessWidget {
  const _FrostedReservationPill({
    required this.count,
    required this.onTap,
  });

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Material(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(999),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(999),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.28),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.confirmation_number_outlined,
                    size: 16,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    count > 0 ? '$count Reservasi' : 'Reservasi',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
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
