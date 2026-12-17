import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_client.dart';
import '../domain/reservation.dart';

class ReservationsRepository {
  const ReservationsRepository(this._client);

  final DioClient _client;

  Future<List<Reservation>> fetchReservations({
    int page = 1,
    int limit = 50,
  }) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/reservations',
        queryParameters: {'page': page, 'limit': limit},
      );

      final body = response.data ?? const <String, dynamic>{};
      final rawList = _extractList(body['data']);
      return rawList
          .whereType<Map<String, dynamic>>()
          .map(Reservation.fromJson)
          .toList();
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<Reservation> createReservation({
    required String destinationId,
    required DateTime visitDate,
    required int people,
  }) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        '/reservations',
        data: {
          'destinationId': destinationId,
          'visitDate': visitDate.toUtc().toIso8601String(),
          'people': people,
        },
      );

      final body = response.data ?? const <String, dynamic>{};
      final data = body['data'];
      if (data is Map<String, dynamic>) {
        return Reservation.fromJson(data);
      }
      throw const ApiException('Respons pembuatan reservasi tidak valid.');
    } catch (e) {
      throw mapDioError(e);
    }
  }
}

List<dynamic> _extractList(dynamic data) {
  if (data is List) return data;
  if (data is Map<String, dynamic>) {
    for (final key in const ['items', 'reservations', 'data', 'rows']) {
      final candidate = data[key];
      if (candidate is List) return candidate;
    }
  }
  return const [];
}

final reservationsRepositoryProvider = Provider<ReservationsRepository>((ref) {
  return ReservationsRepository(ref.watch(dioClientProvider));
});
