import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../domain/destination.dart';
import '../providers/destinations_provider.dart';

class DestinationDetailPage extends ConsumerWidget {
  const DestinationDetailPage({
    required this.destinationId,
    super.key,
  });

  final String destinationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final destination = ref.watch(destinationByIdProvider(destinationId));
    final savedIds = ref.watch(savedDestinationsProvider);
    final textTheme = Theme.of(context).textTheme;
    final isDesktop = MediaQuery.sizeOf(context).width >= 820;
    final pageX = AppSpacing.pageX(isDesktop);

    if (destination == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text('Detail Destinasi')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.explore_off_outlined,
                  size: 48,
                  color: AppColors.textMuted,
                ),
                const SizedBox(height: AppSpacing.md),
                Text('Destinasi tidak ditemukan', style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.lg),
                FilledButton(
                  onPressed: () => context.goNamed('destinations'),
                  child: const Text('Kembali ke Jelajah'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final isSaved = savedIds.contains(destination.id);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 1. Full-Bleed Cinematic Photo Header + Floating Glass Controls
            SizedBox(
              width: double.infinity,
              height: isDesktop ? 440 : 340,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (destination.imageUrl != null)
                    CachedNetworkImage(
                      imageUrl: destination.imageUrl!,
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.medium,
                      placeholder: (_, _) =>
                          Container(color: AppColors.darkCanvas),
                      errorWidget: (_, _, _) => Container(
                        color: AppColors.darkCanvas,
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.landscape_outlined,
                          size: 48,
                          color: Colors.white38,
                        ),
                      ),
                    )
                  else
                    Container(color: AppColors.darkCanvas),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: [0.0, 0.42, 1.0],
                        colors: [
                          Color(0x99161311),
                          Color(0x2E161311),
                          Color(0xEB161311),
                        ],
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
                            pageX,
                            AppSpacing.lg,
                            pageX,
                            AppSpacing.xl,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Floating Glass Back & Bookmark
                              Row(
                                children: [
                                  _GlassCircleAction(
                                    icon: Icons.arrow_back_rounded,
                                    tooltip: 'Kembali',
                                    onTap: () {
                                      if (context.canPop()) {
                                        context.pop();
                                      } else {
                                        context.goNamed('destinations');
                                      }
                                    },
                                  ),
                                  const Spacer(),
                                  _GlassCircleAction(
                                    icon: isSaved
                                        ? Icons.bookmark_rounded
                                        : Icons.bookmark_border_rounded,
                                    tooltip: isSaved ? 'Tersimpan' : 'Simpan',
                                    active: isSaved,
                                    onTap: () => ref
                                        .read(
                                          savedDestinationsProvider.notifier,
                                        )
                                        .toggle(destination.id),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              // Location Coordinate + Editorial Serif Title
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 24,
                                    height: 2.5,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 10),
                                  Flexible(
                                    child: Text(
                                      '${destination.category.toUpperCase()}  ·  ${destination.location.toUpperCase()}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1.6,
                                        color: Color(0xFFFFB499),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                destination.name,
                                style: AppTypography.displaySection(
                                  isDesktop: isDesktop,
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

            // 2. Warm Paper Editorial Story Content
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 880),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    pageX,
                    AppSpacing.xxl,
                    pageX,
                    AppSpacing.xxxl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Hairline Editorial Metadata Strip
                      Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.lg,
                        ),
                        decoration: const BoxDecoration(
                          border: Border(
                            top: BorderSide(color: AppColors.border),
                            bottom: BorderSide(color: AppColors.border),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _DetailMetaCell(
                                label: 'TIKET MASUK',
                                value:
                                    '${formatRupiah(destination.price)} / orang',
                                highlight: true,
                              ),
                            ),
                            Expanded(
                              child: _DetailMetaCell(
                                label: 'KATEGORI',
                                value: destination.category,
                              ),
                            ),
                            if (isDesktop)
                              const Expanded(
                                child: _DetailMetaCell(
                                  label: 'RESERVASI',
                                  value: 'Tersedia Online',
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      const Text(
                        'TENTANG DESTINASI',
                        style: AppTypography.eyebrow,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        destination.description,
                        style: textTheme.bodyLarge?.copyWith(
                          fontSize: isDesktop ? 16.5 : 15,
                          height: 1.75,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.background,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          padding: EdgeInsets.symmetric(horizontal: pageX, vertical: 14),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 880),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TIKET MASUK',
                          style: AppTypography.microLabel(),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${formatRupiah(destination.price)} / orang',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.priceLarge().copyWith(
                            fontSize: 19,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  FilledButton.icon(
                    onPressed: () => context.pushNamed(
                      'reservation-create',
                      pathParameters: {'id': destination.id},
                    ),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    iconAlignment: IconAlignment.end,
                    label: const Text('Buat Reservasi'),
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

class _GlassCircleAction extends StatelessWidget {
  const _GlassCircleAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Material(
            color: active
                ? AppColors.primary
                : Colors.black.withValues(alpha: 0.36),
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: SizedBox(
                width: 42,
                height: 42,
                child: Icon(icon, size: 20, color: Colors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailMetaCell extends StatelessWidget {
  const _DetailMetaCell({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.microLabel()),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.priceMedium(
            color: highlight ? AppColors.primary : AppColors.textPrimary,
          ).copyWith(fontSize: 15),
        ),
      ],
    );
  }
}
