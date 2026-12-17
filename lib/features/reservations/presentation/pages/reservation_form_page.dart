import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../destinations/domain/destination.dart';
import '../../../destinations/presentation/providers/destinations_provider.dart';
import '../providers/reservations_provider.dart';
import '../widgets/reservation_status_badge.dart';

class ReservationFormPage extends ConsumerStatefulWidget {
  const ReservationFormPage({
    required this.destinationId,
    super.key,
  });

  final String destinationId;

  @override
  ConsumerState<ReservationFormPage> createState() =>
      _ReservationFormPageState();
}

class _ReservationFormPageState extends ConsumerState<ReservationFormPage> {
  late DateTime _selectedDate;
  TimeOfDay _selectedTime = const TimeOfDay(hour: 9, minute: 0);
  int _people = 2;

  @override
  void initState() {
    super.initState();
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    _selectedDate = DateTime(tomorrow.year, tomorrow.month, tomorrow.day);
  }

  DateTime get _combinedVisitDate => DateTime(
    _selectedDate.year,
    _selectedDate.month,
    _selectedDate.day,
    _selectedTime.hour,
    _selectedTime.minute,
  );

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final firstDate = DateTime(now.year, now.month, now.day + 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isBefore(firstDate) ? firstDate : _selectedDate,
      firstDate: firstDate,
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  void _submit(Destination destination) {
    ref.read(reservationsProvider.notifier).createReservation(
      destination: destination,
      visitDate: _combinedVisitDate,
      people: _people,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Reservasi ke ${destination.name} berhasil dibuat.'),
      ),
    );
    context.goNamed('reservations');
  }

  @override
  Widget build(BuildContext context) {
    final destination = ref.watch(destinationByIdProvider(widget.destinationId));
    final textTheme = Theme.of(context).textTheme;
    final isDesktop = MediaQuery.sizeOf(context).width >= 820;

    if (destination == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text('Buat Reservasi')),
        body: Center(
          child: FilledButton(
            onPressed: () => context.goNamed('destinations'),
            child: const Text('Kembali ke Jelajah'),
          ),
        ),
      );
    }

    final totalPrice = destination.price * _people;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Buat Reservasi'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.pageX(false),
              AppSpacing.lg,
              AppSpacing.pageX(false),
              AppSpacing.xxxl,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Vistara Pass Photo Header Strip
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppRadius.lg),
                    ),
                    child: SizedBox(
                      height: 150,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (destination.imageUrl != null)
                            CachedNetworkImage(
                              imageUrl: destination.imageUrl!,
                              fit: BoxFit.cover,
                              errorWidget: (_, _, _) =>
                                  Container(color: AppColors.darkCanvas),
                            )
                          else
                            Container(color: AppColors.darkCanvas),
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                stops: [0.0, 0.45, 1.0],
                                colors: [
                                  Color(0x66161311),
                                  Color(0x33161311),
                                  Color(0xE0161311),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            top: AppSpacing.md,
                            left: AppSpacing.lg,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.45),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.pill,
                                ),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.25),
                                ),
                              ),
                              child: const Text(
                                'VISTARA PASS',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.5,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: AppSpacing.lg,
                            right: AppSpacing.lg,
                            bottom: AppSpacing.lg,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  destination.location.toUpperCase(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.microLabel(
                                    color: const Color(0xFFFFB499),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  destination.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.cardTitle(),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 2. Form Controls
                  Padding(
                    padding: EdgeInsets.all(
                      isDesktop ? AppSpacing.xl : AppSpacing.lg,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'JADWAL KUNJUNGAN',
                          style: AppTypography.microLabel(),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _pickDate,
                                style: OutlinedButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.sm,
                                    ),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 17,
                                ),
                                label: Text(
                                  '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _pickTime,
                                style: OutlinedButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.sm,
                                    ),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.schedule_outlined,
                                  size: 17,
                                ),
                                label: Text(_selectedTime.format(context)),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Dipilih: ${formatDateIndo(_combinedVisitDate)}',
                          style: textTheme.labelSmall,
                        ),
                        const SizedBox(height: AppSpacing.xl),

                        // Visitor Stepper
                        Text(
                          'JUMLAH PENGUNJUNG',
                          style: AppTypography.microLabel(),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.lg,
                            AppSpacing.md,
                            AppSpacing.md,
                            AppSpacing.md,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceSubtle,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Pengunjung',
                                      style: textTheme.titleMedium,
                                    ),
                                    Text(
                                      'Fleksibel 1–100 orang',
                                      style: textTheme.labelSmall,
                                    ),
                                  ],
                                ),
                              ),
                              _PassStepperButton(
                                icon: Icons.remove_rounded,
                                onPressed: _people > 1
                                    ? () => setState(() => _people--)
                                    : null,
                              ),
                              SizedBox(
                                width: 38,
                                child: Text(
                                  '$_people',
                                  textAlign: TextAlign.center,
                                  style: textTheme.titleLarge,
                                ),
                              ),
                              _PassStepperButton(
                                icon: Icons.add_rounded,
                                primary: true,
                                onPressed: _people < 100
                                    ? () => setState(() => _people++)
                                    : null,
                              ),
                            ],
                          ),
                        ),
                        const Divider(height: AppSpacing.xxl),

                        // Summary
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${formatRupiah(destination.price)} × $_people orang',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodyMedium,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Text(
                              formatRupiah(totalPrice),
                              style: AppTypography.priceMedium(),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'ESTIMASI TOTAL',
                                style: AppTypography.microLabel(),
                              ),
                            ),
                            Text(
                              formatRupiah(totalPrice),
                              style: AppTypography.priceLarge(),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        FilledButton.icon(
                          onPressed: () => _submit(destination),
                          icon: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                          ),
                          iconAlignment: IconAlignment.end,
                          label: const Text('Konfirmasi Reservasi'),
                        ),
                      ],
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

class _PassStepperButton extends StatelessWidget {
  const _PassStepperButton({
    required this.icon,
    required this.onPressed,
    this.primary = false,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Material(
      color: !enabled
          ? AppColors.border
          : primary
          ? AppColors.primary
          : Colors.white,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(
            icon,
            size: 18,
            color: !enabled
                ? AppColors.textMuted
                : primary
                ? Colors.white
                : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
