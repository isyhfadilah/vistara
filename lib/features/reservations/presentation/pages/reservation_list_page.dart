import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../destinations/domain/destination.dart';
import '../../domain/reservation.dart';
import '../providers/reservations_provider.dart';
import '../widgets/reservation_status_badge.dart';

class ReservationListPage extends ConsumerWidget {
  const ReservationListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reservations = ref.watch(filteredReservationsProvider);
    final activeFilter = ref.watch(reservationFilterProvider);
    final textTheme = Theme.of(context).textTheme;
    final isDesktop = MediaQuery.sizeOf(context).width >= 820;
    final pageX = AppSpacing.pageX(isDesktop);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: !isDesktop,
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Editorial Header
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    pageX,
                    isDesktop ? AppSpacing.xxxl : AppSpacing.xl,
                    pageX,
                    AppSpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 24,
                            height: 2.5,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            'TIKET & RIWAYAT',
                            style: AppTypography.eyebrow,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text.rich(
                        TextSpan(
                          style: AppTypography.displaySection(
                            isDesktop: isDesktop,
                          ),
                          children: [
                            const TextSpan(text: 'Reservasi '),
                            TextSpan(
                              text: 'saya.',
                              style: AppTypography.sectionAccent(
                                isDesktop: isDesktop,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Terracotta Underline Status Tabs
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: pageX),
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: AppColors.border),
                      ),
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _StatusUnderlineTab(
                            label: 'Semua',
                            selected: activeFilter == null,
                            onTap: () => ref
                                .read(reservationFilterProvider.notifier)
                                .select(null),
                          ),
                          const SizedBox(width: 24),
                          for (final status in ReservationStatus.values) ...[
                            _StatusUnderlineTab(
                              label: status.label,
                              selected: activeFilter == status,
                              onTap: () => ref
                                  .read(reservationFilterProvider.notifier)
                                  .select(status),
                            ),
                            const SizedBox(width: 24),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Reservation List or Empty State
                Expanded(
                  child: reservations.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.xxl),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(AppSpacing.lg),
                                  decoration: const BoxDecoration(
                                    color: AppColors.primarySoft,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.confirmation_number_outlined,
                                    size: 34,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.lg),
                                Text(
                                  'Belum ada reservasi',
                                  style: textTheme.titleMedium,
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  'Yuk, pilih destinasi favoritmu dan jadwalkan kunjungan!',
                                  style: textTheme.bodyMedium,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: AppSpacing.lg),
                                FilledButton.icon(
                                  onPressed: () =>
                                      context.goNamed('destinations'),
                                  icon: const Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 18,
                                  ),
                                  iconAlignment: IconAlignment.end,
                                  label: const Text('Jelajah Destinasi'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: EdgeInsets.fromLTRB(
                            pageX,
                            AppSpacing.xs,
                            pageX,
                            AppSpacing.xxl,
                          ),
                          itemCount: reservations.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpacing.md),
                          itemBuilder: (context, index) {
                            final item = reservations[index];
                            return _ReservationPassCard(
                              reservation: item,
                              onTap: () => _showDetail(context, item),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDetail(BuildContext context, Reservation reservation) {
    final textTheme = Theme.of(context).textTheme;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.lg),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.xs,
              AppSpacing.xl,
              AppSpacing.xl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        reservation.destinationName,
                        style: AppTypography.cardTitle(
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    ReservationStatusBadge(status: reservation.status),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  reservation.destinationLocation,
                  style: textTheme.bodyMedium,
                ),
                const Divider(height: AppSpacing.xxl),
                _DetailRow(label: 'Kode Reservasi', value: reservation.id),
                const SizedBox(height: AppSpacing.md),
                _DetailRow(
                  label: 'Jadwal Kunjungan',
                  value: formatDateIndo(reservation.visitDate),
                ),
                const SizedBox(height: AppSpacing.md),
                _DetailRow(
                  label: 'Jumlah Pengunjung',
                  value: '${reservation.people} orang',
                ),
                const SizedBox(height: AppSpacing.md),
                _DetailRow(
                  label: 'Estimasi Total',
                  value: formatRupiah(reservation.totalPrice),
                  highlight: true,
                ),
                const SizedBox(height: AppSpacing.xl),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Tutup'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatusUnderlineTab extends StatelessWidget {
  const _StatusUnderlineTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.only(bottom: 12, top: 4),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? AppColors.primary : Colors.transparent,
              width: 2.5,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.textPrimary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _ReservationPassCard extends StatelessWidget {
  const _ReservationPassCard({
    required this.reservation,
    required this.onTap,
  });

  final Reservation reservation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: SizedBox(
                  width: 82,
                  height: 82,
                  child: reservation.destinationImageUrl != null
                      ? CachedNetworkImage(
                          imageUrl: reservation.destinationImageUrl!,
                          fit: BoxFit.cover,
                          errorWidget: (_, _, _) => Container(
                            color: AppColors.primarySoft,
                            child: const Icon(
                              Icons.landscape_outlined,
                              color: AppColors.primary,
                            ),
                          ),
                        )
                      : Container(
                          color: AppColors.primarySoft,
                          child: const Icon(
                            Icons.landscape_outlined,
                            color: AppColors.primary,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            reservation.destinationName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.cardTitle(
                              color: AppColors.textPrimary,
                            ).copyWith(fontSize: 21),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        ReservationStatusBadge(status: reservation.status),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 13.5,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            formatDateIndo(reservation.visitDate),
                            style: textTheme.labelSmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${reservation.people} orang',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyMedium,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          formatRupiah(reservation.totalPrice),
                          style: AppTypography.priceMedium(
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Expanded(child: Text(label, style: textTheme.bodyMedium)),
        const SizedBox(width: AppSpacing.md),
        Text(
          value,
          style: highlight
              ? AppTypography.priceLarge().copyWith(fontSize: 18)
              : AppTypography.priceMedium(),
        ),
      ],
    );
  }
}
