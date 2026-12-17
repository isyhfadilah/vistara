import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../domain/destination.dart';

/// Kartu destinasi modern: Full-Bleed Portrait Poster + Floating Frosted Glass Dock.
/// - Foto penuh ber-radius 22 px dengan efek hover zoom halus
/// - Satu tombol bookmark minimalis di sudut kanan atas
/// - Floating frosted glass dock di bagian bawah berisi lokasi, judul Instrument Serif,
///   harga tiket, dan tombol panah bulat Terracotta Coral (#D95D39).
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

  @override
  Widget build(BuildContext context) {
    final dest = widget.destination;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // 1. Full-Bleed Destination Photo with Subtle Hover Zoom
              AnimatedScale(
                scale: _hovered ? 1.05 : 1.0,
                duration: const Duration(milliseconds: 380),
                curve: Curves.easeOutCubic,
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

              // 2. Subtle Bottom Vignette so the Glass Dock floats cleanly
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.0, 0.52, 1.0],
                    colors: [
                      Color(0x2E161311),
                      Colors.transparent,
                      Color(0xA6161311),
                    ],
                  ),
                ),
              ),

              // 3. Single Minimalist Bookmark Button (Top-Right)
              Positioned(
                top: 14,
                right: 14,
                child: ClipOval(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Material(
                      color: widget.isSaved
                          ? AppColors.primary
                          : Colors.black.withValues(alpha: 0.34),
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: widget.onToggleSave,
                        child: SizedBox(
                          width: 38,
                          height: 38,
                          child: Icon(
                            widget.isSaved
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // 4. Floating Frosted Glass Dock (Bottom)
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF161311).withValues(alpha: 0.56),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.18),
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
                                const SizedBox(height: 6),
                                Text(
                                  '${formatRupiah(dest.price)} / orang',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white.withValues(alpha: 0.86),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: _hovered
                                  ? AppColors.primaryDark
                                  : AppColors.primary,
                              shape: BoxShape.circle,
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
          ),
        ),
      ),
    );
  }
}
