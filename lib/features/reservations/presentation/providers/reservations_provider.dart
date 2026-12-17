import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../destinations/domain/destination.dart';
import '../../data/reservations_repository.dart';
import '../../domain/reservation.dart';

class ReservationsNotifier extends AsyncNotifier<List<Reservation>> {
  @override
  Future<List<Reservation>> build() async {
    final isLoggedIn = ref.watch(authProvider.select((s) => s.isLoggedIn));
    if (!isLoggedIn) return const [];

    final repo = ref.watch(reservationsRepositoryProvider);
    return repo.fetchReservations(page: 1, limit: 50);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() {
      return ref.read(reservationsRepositoryProvider).fetchReservations(
        page: 1,
        limit: 50,
      );
    });
  }

  Future<void> createReservation({
    required Destination destination,
    required DateTime visitDate,
    required int people,
  }) async {
    final created = await ref
        .read(reservationsRepositoryProvider)
        .createReservation(
          destinationId: destination.id,
          visitDate: visitDate,
          people: people,
        );

    final current = state.asData?.value ?? const <Reservation>[];
    state = AsyncData([created, ...current]);
  }
}

final reservationsProvider =
    AsyncNotifierProvider<ReservationsNotifier, List<Reservation>>(
      ReservationsNotifier.new,
    );

class ReservationFilterNotifier extends Notifier<ReservationStatus?> {
  @override
  ReservationStatus? build() => null;

  void select(ReservationStatus? status) => state = status;
}

final reservationFilterProvider =
    NotifierProvider<ReservationFilterNotifier, ReservationStatus?>(
      ReservationFilterNotifier.new,
    );

final filteredReservationsProvider = Provider<AsyncValue<List<Reservation>>>((
  ref,
) {
  final filter = ref.watch(reservationFilterProvider);
  final asyncItems = ref.watch(reservationsProvider);
  return asyncItems.whenData((items) {
    if (filter == null) return items;
    return items.where((item) => item.status == filter).toList();
  });
});
