import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/token_storage.dart';

class AuthUser {
  const AuthUser({
    required this.email,
    this.id,
    this.name,
    this.role,
    this.groupId,
  });

  final String? id;
  final String? name;
  final String email;
  final String? role;
  final int? groupId;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    final rawGroup = json['groupId'] ?? json['group_id'];
    return AuthUser(
      id: json['id']?.toString(),
      name: json['name']?.toString(),
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString(),
      groupId: rawGroup is int ? rawGroup : int.tryParse('$rawGroup'),
    );
  }
}

class AuthRepository {
  const AuthRepository({
    required DioClient client,
    required TokenStorage tokenStorage,
  }) : _client = client,
       _tokenStorage = tokenStorage;

  final DioClient _client;
  final TokenStorage _tokenStorage;

  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {
          'email': email.trim(),
          'password': password,
        },
      );

      final body = response.data ?? const <String, dynamic>{};
      final data = body['data'];
      String? token;
      Map<String, dynamic>? userMap;

      if (data is Map<String, dynamic>) {
        token = data['token']?.toString();
        if (data['user'] is Map<String, dynamic>) {
          userMap = data['user'] as Map<String, dynamic>;
        } else if (data['email'] != null) {
          userMap = data;
        }
      }

      if (token == null || token.isEmpty) {
        throw const ApiException('Token autentikasi tidak ditemukan dari server.');
      }

      await _tokenStorage.saveToken(token);

      // Verifikasi profil sesi & role/groupId langsung dari server (GET /auth/me)
      try {
        return await fetchMe();
      } catch (_) {
        if (userMap != null) return AuthUser.fromJson(userMap);
        return AuthUser(email: email.trim());
      }
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<AuthUser> fetchMe() async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>('/auth/me');
      final body = response.data ?? const <String, dynamic>{};
      final data = body['data'];
      if (data is Map<String, dynamic>) {
        final userMap = data['user'] is Map<String, dynamic>
            ? data['user'] as Map<String, dynamic>
            : data;
        return AuthUser.fromJson(userMap);
      }
      throw const ApiException('Format profil sesi tidak valid.');
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<String?> readSavedToken() => _tokenStorage.readToken();

  Future<void> logout() async {
    try {
      await _client.dio.post<void>('/auth/logout');
    } catch (_) {
      // Tetap hapus token lokal walau request logout gagal/token sudah kedaluwarsa.
    } finally {
      await _tokenStorage.clearToken();
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    client: ref.watch(dioClientProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
  );
});
