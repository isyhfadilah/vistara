import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_client.dart';
import '../domain/destination.dart';

class DestinationsRepository {
  const DestinationsRepository(this._client);

  final DioClient _client;

  Future<List<Destination>> fetchDestinations({
    int page = 1,
    int limit = 50,
    String? search,
  }) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/destinations',
        queryParameters: {
          'page': page,
          'limit': limit,
          if (search != null && search.trim().isNotEmpty)
            'search': search.trim(),
        },
      );

      final body = response.data ?? const <String, dynamic>{};
      final rawList = _extractList(body['data']);
      return rawList
          .whereType<Map<String, dynamic>>()
          .map(Destination.fromJson)
          .toList();
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<Destination> fetchDestinationById(String id) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/destinations/$id',
      );
      final body = response.data ?? const <String, dynamic>{};
      final data = body['data'];
      if (data is Map<String, dynamic>) {
        return Destination.fromJson(data);
      }
      throw const ApiException('Detail destinasi tidak ditemukan.');
    } catch (e) {
      throw mapDioError(e);
    }
  }
}

List<dynamic> _extractList(dynamic data) {
  if (data is List) return data;
  if (data is Map<String, dynamic>) {
    for (final key in const ['items', 'destinations', 'data', 'rows']) {
      final candidate = data[key];
      if (candidate is List) return candidate;
    }
  }
  return const [];
}

final destinationsRepositoryProvider = Provider<DestinationsRepository>((ref) {
  return DestinationsRepository(ref.watch(dioClientProvider));
});
