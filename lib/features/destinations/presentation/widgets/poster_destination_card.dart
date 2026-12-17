import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../domain/destination.dart';

/// Kartu destinasi modern: Full-Bleed Portrait Poster + Translucent Glass Dock.
/// Dioptimalkan untuk animasi 60fps silky-smooth:
/// - Single AnimationController + RepaintBoundary (zero relayout, zero BackdropFilter jank)
/// - Pure GPU Transform untuk card lift, photo zoom, dan arrow glide
/// - Tactile press feedback ringan & bookmark pop micro-animation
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

class _PosterDestinationCardState extends State<PosterDestinationCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _hoverController;
  late final Animation<double> _hoverAnim;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      reverseDuration: const Duration(milliseconds: 220),
    );
    _hoverAnim = CurvedAnimation(
      parent: _hoverController,
      curve: Curves.easeOutQuart,
      reverseCurve: Curves.easeInOutCubic,
    );
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  void _setHovered(bool value) {
    if (value) {
      _hoverController.forward();
    } else {
      _hoverController.reverse();
      if (_pressed) setState(() => _pressed = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dest = widget.destination;

    // Pre-build static photo child so AnimatedBuilder never rebuilds CachedNetworkImage
    final photoChild = dest.imageUrl != null
        ? CachedNetworkImage(
            imageUrl: dest.imageUrl!,
            fit: BoxFit.cover,
            placeholder: (_, _) => Container(color: AppColors.darkCanvas),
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
          );

    return RepaintBoundary(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => _setHovered(true),
        onExit: (_) => _setHovered(false),
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: widget.onTap,
          child: AnimatedScale(
            scale: _pressed ? 0.98 : 1.0,
            duration: const Duration(milliseconds: 110),
            curve: Curves.easeOutCubic,
            child: AnimatedBuilder(
              animation: _hoverAnim,
              child: photoChild,
              builder: (context, cachedPhoto) {
                final t = _hoverAnim.value;
                final liftY = -6.0 * t;
                final photoScale = 1.0 + (0.06 * t);
                final shadowAlpha = lerpDouble(0.10, 0.24, t)!;
                final shadowBlur = lerpDouble(14.0, 28.0, t)!;
                final shadowY = lerpDouble(6.0, 14.0, t)!;
                final borderAlpha = lerpDouble(0.16, 0.30, t)!;
                final dockAlpha = lerpDouble(0.76, 0.86, t)!;

                return Transform.translate(
                  offset: Offset(0, liftY),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF161311).withValues(
                            alpha: shadowAlpha,
                          ),
                          blurRadius: shadowBlur,
                          offset: Offset(0, shadowY),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          // 1. GPU-Transformed Full-Bleed Photo
                          Transform.scale(
                            scale: photoScale,
                            child: cachedPhoto,
                          ),

                          // 2. Editorial Vignette
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                stops: [0.0, 0.48, 1.0],
                                colors: [
                                  Color(0x33161311),
                                  Colors.transparent,
                                  Color(0xB8161311),
                                ],
                              ),
                            ),
                          ),

                          // 3. Minimalist Bookmark Button (Top-Right)
                          Positioned(
                            top: 14,
                            right: 14,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeOutCubic,
                              decoration: BoxDecoration(
                                color: widget.isSaved
                                    ? AppColors.primary
                                    : const Color(0x99161311),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.22),
                                ),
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
                                      duration: const Duration(
                                        milliseconds: 200,
                                      ),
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

                          // 4. Sleek Translucent Dark-Glass Dock (Zero BackdropFilter Lag)
                          Positioned(
                            left: 12,
                            right: 12,
                            bottom: 12,
                            child: Container(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                14,
                                12,
                                14,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF161311).withValues(
                                  alpha: dockAlpha,
                                ),
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    const Color(0xFF231E1B).withValues(
                                      alpha: dockAlpha,
                                    ),
                                    const Color(0xFF14110F).withValues(
                                      alpha: dockAlpha,
                                    ),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: Colors.white.withValues(
                                    alpha: borderAlpha,
                                  ),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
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
                                            color: Color(0xFFFF9670),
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
                                        const SizedBox(height: 5),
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
                                  Transform.scale(
                                    scale: 1.0 + (0.07 * t),
                                    child: Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: Color.lerp(
                                          AppColors.primary,
                                          AppColors.primaryDark,
                                          t * 0.35,
                                        ),
                                        shape: BoxShape.circle,
                                        boxShadow: t > 0.01
                                            ? [
                                                BoxShadow(
                                                  color: AppColors.primary
                                                      .withValues(
                                                        alpha: 0.45 * t,
                                                      ),
                                                  blurRadius: 14 * t,
                                                  offset: Offset(0, 4 * t),
                                                ),
                                              ]
                                            : const [],
                                      ),
                                      child: Transform.translate(
                                        offset: Offset(2.5 * t, 0),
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
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
