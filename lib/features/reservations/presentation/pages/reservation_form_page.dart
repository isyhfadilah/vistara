import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/widgets/vistara_button.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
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
  int _people = 1;
  bool _submitting = false;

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

  Future<void> _submit(Destination destination) async {
    if (!ref.read(authProvider).isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Silakan masuk terlebih dahulu untuk membuat reservasi.',
          ),
        ),
      );
      final from = Uri.encodeComponent(
        '/destinations/${destination.id}/reserve',
      );
      context.go('/login?from=$from');
      return;
    }

    setState(() => _submitting = true);
    try {
      await ref.read(reservationsProvider.notifier).createReservation(
        destination: destination,
        visitDate: _combinedVisitDate,
        people: _people,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Reservasi ke ${destination.name} berhasil dibuat.'),
        ),
      );
      context.goNamed('reservations');
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal membuat reservasi. Silakan coba lagi.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final destination = ref.watch(destinationByIdProvider(widget.destinationId));
    final textTheme = Theme.of(context).textTheme;

    if (destination == null) {
      return Scaffold(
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
      appBar: AppBar(title: const Text('Buat Reservasi')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            width: 72,
                            height: 72,
                            child: destination.imageUrl != null
                                ? CachedNetworkImage(
                                    imageUrl: destination.imageUrl!,
                                    fit: BoxFit.cover,
                                    errorWidget: (_, __, ___) => Container(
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
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                destination.name,
                                style: textTheme.titleMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                destination.location,
                                style: textTheme.bodyMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${formatRupiah(destination.price)} / orang',
                                style: textTheme.labelLarge?.copyWith(
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text('Jadwal Kunjungan', style: textTheme.titleMedium),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickDate,
                        icon: const Icon(Icons.calendar_today_outlined, size: 18),
                        label: Text(
                          '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickTime,
                        icon: const Icon(Icons.schedule_outlined, size: 18),
                        label: Text(_selectedTime.format(context)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Dipilih: ${formatDateIndo(_combinedVisitDate)}',
                  style: textTheme.labelSmall,
                ),
                const SizedBox(height: 24),
                Text('Jumlah Pengunjung', style: textTheme.titleMedium),
                const SizedBox(height: 10),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Pengunjung', style: textTheme.bodyLarge),
                              Text(
                                'Minimal 1, maksimal 100 orang',
                                style: textTheme.labelSmall,
                              ),
                            ],
                          ),
                        ),
                        IconButton.outlined(
                          onPressed: _people > 1
                              ? () => setState(() => _people--)
                              : null,
                          icon: const Icon(Icons.remove_rounded),
                        ),
                        SizedBox(
                          width: 44,
                          child: Text(
                            '$_people',
                            textAlign: TextAlign.center,
                            style: textTheme.titleLarge,
                          ),
                        ),
                        IconButton.outlined(
                          onPressed: _people < 100
                              ? () => setState(() => _people++)
                              : null,
                          icon: const Icon(Icons.add_rounded),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Card(
                  color: AppColors.surfaceSubtle,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${formatRupiah(destination.price)} × $_people orang',
                              style: textTheme.bodyMedium,
                            ),
                            Text(
                              formatRupiah(totalPrice),
                              style: textTheme.bodyLarge,
                            ),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Divider(),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Estimasi Total',
                              style: textTheme.titleMedium,
                            ),
                            Text(
                              formatRupiah(totalPrice),
                              style: textTheme.titleLarge?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                VistaraButton(
                  label: 'Konfirmasi Reservasi',
                  icon: Icons.arrow_forward_rounded,
                  size: VistaraButtonSize.lg,
                  expanded: true,
                  loading: _submitting,
                  onPressed: () => _submit(destination),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
