import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../destinations/domain/destination.dart';
import '../../domain/reservation.dart';

class ReservationsNotifier extends Notifier<List<Reservation>> {
  @override
  List<Reservation> build() {
    final now = DateTime.now();
    return [
      Reservation(
        id: 'res-101',
        destinationId: 'dest-1',
        destinationName: 'Kawah Putih Ciwidey',
        destinationLocation: 'Bandung, Jawa Barat',
        pricePerPerson: 85000,
        visitDate: now.add(const Duration(days: 5, hours: 2)),
        people: 2,
        status: ReservationStatus.confirmed,
        createdAt: now.subtract(const Duration(days: 1)),
        destinationImageUrl:
            'https://images.unsplash.com/photo-1588668214407-6ea9a6d8c272?auto=format&fit=crop&w=1000&q=80',
      ),
      Reservation(
        id: 'res-102',
        destinationId: 'dest-4',
        destinationName: 'Taman Nasional Bromo',
        destinationLocation: 'Probolinggo, Jawa Timur',
        pricePerPerson: 125000,
        visitDate: now.add(const Duration(days: 12)),
        people: 4,
        status: ReservationStatus.pending,
        createdAt: now.subtract(const Duration(hours: 6)),
        destinationImageUrl:
            'https://images.unsplash.com/photo-1589309736404-2e142a2acdf0?auto=format&fit=crop&w=1000&q=80',
      ),
      Reservation(
        id: 'res-103',
        destinationId: 'dest-5',
        destinationName: 'Desa Wisata Penglipuran',
        destinationLocation: 'Bangli, Bali',
        pricePerPerson: 50000,
        visitDate: now.subtract(const Duration(days: 10)),
        people: 3,
        status: ReservationStatus.completed,
        createdAt: now.subtract(const Duration(days: 15)),
        destinationImageUrl:
            'https://images.unsplash.com/photo-1555400038-63f5ba517a47?auto=format&fit=crop&w=1000&q=80',
      ),
    ];
  }

  void createReservation({
    required Destination destination,
    required DateTime visitDate,
    required int people,
  }) {
    final now = DateTime.now();
    final reservation = Reservation(
      id: 'res-${now.millisecondsSinceEpoch}',
      destinationId: destination.id,
      destinationName: destination.name,
      destinationLocation: destination.location,
      pricePerPerson: destination.price,
      visitDate: visitDate,
      people: people,
      status: ReservationStatus.pending,
      createdAt: now,
      destinationImageUrl: destination.imageUrl,
    );
    state = [reservation, ...state];
  }
}

final reservationsProvider =
    NotifierProvider<ReservationsNotifier, List<Reservation>>(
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

final filteredReservationsProvider = Provider<List<Reservation>>((ref) {
  final filter = ref.watch(reservationFilterProvider);
  final items = ref.watch(reservationsProvider);
  if (filter == null) return items;
  return items.where((item) => item.status == filter).toList();
});
