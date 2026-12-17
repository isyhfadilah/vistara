import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../domain/destination.dart';

/// Kartu destinasi modern: Full-Bleed Portrait Poster + Floating Frosted Glass Dock.
/// Dilengkapi micro-interactions halus (GPU-accelerated):
/// - Tactile press bounce (mobile & desktop)
/// - Smooth hover lift (-6px), ambient shadow, & photo zoom (1.07x)
/// - Interactive glass dock: preview deskripsi singkat muncul halus + panah Terracotta meluncur
/// - Bookmark scale-pop animation
class PosterDestinationCard extends StatefulWidget {
  const PosterDestinationCard({
    required this.destination,
    required this.isSaved,
    required this.onTap,
    required this.onToggleSave,
    super.key,
  });

  final Destination destination;
  final bool isSaved;
  final VoidCallback onTap;
  final VoidCallback onToggleSave;

  @override
  State<PosterDestinationCard> createState() => _PosterDestinationCardState();
}

class _PosterDestinationCardState extends State<PosterDestinationCard> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final dest = widget.destination;
    final activeElevation = _hovered && !_pressed;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
      }),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed ? 0.975 : 1.0,
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            transform: Matrix4.translationValues(
              0,
              activeElevation ? -6 : 0,
              0,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF161311).withValues(
                    alpha: activeElevation ? 0.22 : 0.08,
                  ),
                  blurRadius: activeElevation ? 28 : 14,
                  offset: Offset(0, activeElevation ? 14 : 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // 1. Full-Bleed Destination Photo with Silky Hover Zoom
                  AnimatedScale(
                    scale: _hovered ? 1.07 : 1.0,
                    duration: const Duration(milliseconds: 480),
                    curve: Curves.easeOutQuart,
                    child: dest.imageUrl != null
                        ? CachedNetworkImage(
                            imageUrl: dest.imageUrl!,
                            fit: BoxFit.cover,
                            placeholder: (_, _) =>
                                Container(color: AppColors.darkCanvas),
                            errorWidget: (_, _, _) => Container(
                              color: AppColors.darkCanvas,
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.landscape_outlined,
                                size: 36,
                                color: Colors.white38,
                              ),
                            ),
                          )
                        : Container(
                            color: AppColors.darkCanvas,
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.landscape_outlined,
                              size: 36,
                              color: Colors.white38,
                            ),
                          ),
                  ),

                  // 2. Subtle Dynamic Vignette
                  AnimatedOpacity(
                    opacity: _hovered ? 1.0 : 0.85,
                    duration: const Duration(milliseconds: 300),
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0.0, 0.48, 1.0],
                          colors: [
                            Color(0x33161311),
                            Colors.transparent,
                            Color(0xBF161311),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // 3. Minimalist Bookmark Button with Pop Micro-Animation
                  Positioned(
                    top: 14,
                    right: 14,
                    child: ClipOval(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          decoration: BoxDecoration(
                            color: widget.isSaved
                                ? AppColors.primary
                                : Colors.black.withValues(alpha: 0.36),
                            shape: BoxShape.circle,
                          ),
                          child: Material(
                            color: Colors.transparent,
                            shape: const CircleBorder(),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: widget.onToggleSave,
                              child: SizedBox(
                                width: 38,
                                height: 38,
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 220),
                                  transitionBuilder: (child, anim) =>
                                      ScaleTransition(
                                        scale: anim,
                                        child: child,
                                      ),
                                  child: Icon(
                                    widget.isSaved
                                        ? Icons.bookmark_rounded
                                        : Icons.bookmark_border_rounded,
                                    key: ValueKey(widget.isSaved),
                                    size: 18,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 4. Interactive Floating Frosted Glass Dock (Bottom)
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 12,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOutCubic,
                          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF161311).withValues(
                              alpha: _hovered ? 0.68 : 0.56,
                            ),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: Colors.white.withValues(
                                alpha: _hovered ? 0.28 : 0.16,
                              ),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '${dest.category.toUpperCase()}  ·  ${dest.location}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1.1,
                                        color: Color(0xFFFFB499),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      dest.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.editorialSerif(
                                        size: 24,
                                        color: Colors.white,
                                        height: 1.1,
                                      ),
                                    ),
                                    // Smoothly reveals 1-line story tease on hover
                                    AnimatedSize(
                                      duration: const Duration(
                                        milliseconds: 280,
                                      ),
                                      curve: Curves.easeOutCubic,
                                      alignment: Alignment.topLeft,
                                      child: _hovered
                                          ? Padding(
                                              padding: const EdgeInsets.only(
                                                top: 5,
                                              ),
                                              child: Text(
                                                dest.description,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  height: 1.35,
                                                  color: Colors.white
                                                      .withValues(alpha: 0.78),
                                                ),
                                              ),
                                            )
                                          : const SizedBox.shrink(),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${formatRupiah(dest.price)} / orang',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white.withValues(
                                          alpha: 0.88,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              AnimatedScale(
                                scale: _hovered ? 1.08 : 1.0,
                                duration: const Duration(milliseconds: 240),
                                curve: Curves.easeOutCubic,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 240),
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: _hovered
                                        ? AppColors.primary
                                        : AppColors.primary.withValues(
                                            alpha: 0.92,
                                          ),
                                    shape: BoxShape.circle,
                                    boxShadow: _hovered
                                        ? [
                                            BoxShadow(
                                              color: AppColors.primary
                                                  .withValues(alpha: 0.50),
                                              blurRadius: 14,
                                              offset: const Offset(0, 4),
                                            ),
                                          ]
                                        : const [],
                                  ),
                                  child: AnimatedSlide(
                                    offset: _hovered
                                        ? const Offset(0.08, 0)
                                        : Offset.zero,
                                    duration: const Duration(milliseconds: 240),
                                    curve: Curves.easeOutCubic,
                                    child: const Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 18,
                                      color: Colors.white,
                                    ),
                                  ),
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
        ),
      ),
    );
  }
}
