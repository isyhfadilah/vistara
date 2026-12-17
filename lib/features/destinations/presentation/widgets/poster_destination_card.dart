import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../domain/destination.dart';

/// Kartu destinasi modern: Full-Bleed Portrait Poster + Translucent Glass Dock.
/// Dioptimalkan untuk transisi ultra-halus (zero "deg" / zero frame-1 hitch):
/// - Bingkai kartu & shadow statis (tidak memicu re-blur shadow per frame)
/// - Foto di-scale murni lewat GPU Transform di dalam RepaintBoundary terpisah
///   dengan FilterQuality.medium dan kurva S-curve lembut (easeInOutCubic, 450ms)
/// - Tombol panah Terracotta meluncur selaras dengan kurva yang sama.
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
      duration: const Duration(milliseconds: 450),
      reverseDuration: const Duration(milliseconds: 360),
    );
    // S-curve halus: mulai lembut dari kecepatan 0 (tidak "deg") lalu berhenti halus.
    _hoverAnim = CurvedAnimation(
      parent: _hoverController,
      curve: Curves.easeInOutCubic,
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

    // Pre-build & isolate photo texture with FilterQuality.medium for silky sub-pixel scaling
    final photoChild = RepaintBoundary(
      child: dest.imageUrl != null
          ? CachedNetworkImage(
              imageUrl: dest.imageUrl!,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.medium,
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
            scale: _pressed ? 0.985 : 1.0,
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOutCubic,
            child: DecoratedBox(
              // Static ambient shadow — tidak di-blur ulang per frame sehingga 0 hitch
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF161311).withValues(alpha: 0.14),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // 1. Silky GPU-Only Photo Zoom (1.0 -> 1.045)
                    AnimatedBuilder(
                      animation: _hoverAnim,
                      child: photoChild,
                      builder: (context, child) {
                        final scale = 1.0 + (0.045 * _hoverAnim.value);
                        return Transform.scale(
                          scale: scale,
                          alignment: Alignment.center,
                          child: child,
                        );
                      },
                    ),

                    // 2. Editorial Vignette (statis)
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
                        duration: const Duration(milliseconds: 220),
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
                                duration: const Duration(milliseconds: 220),
                                transitionBuilder: (child, anim) =>
                                    ScaleTransition(scale: anim, child: child),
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

                    // 4. Sleek Translucent Dark-Glass Dock (border & arrow synced smoothly)
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 12,
                      child: AnimatedBuilder(
                        animation: _hoverAnim,
                        builder: (context, _) {
                          final t = _hoverAnim.value;
                          final borderAlpha = lerpDouble(0.16, 0.34, t)!;

                          return Container(
                            padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Color(0xCC231E1B),
                                  Color(0xD914110F),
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
                                  scale: 1.0 + (0.06 * t),
                                  child: Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: Color.lerp(
                                        AppColors.primary,
                                        AppColors.primaryDark,
                                        t * 0.3,
                                      ),
                                      shape: BoxShape.circle,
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
    );
  }
}
