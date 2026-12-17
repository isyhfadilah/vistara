import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

ApiException mapDioError(Object error) {
  if (error is ApiException) return error;

  if (error is DioException) {
    final status = error.response?.statusCode;
    final serverMsg = _extractServerMessage(error.response?.data);

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return const ApiException(
        'Koneksi ke server melebihi batas waktu. Periksa internet lalu coba lagi.',
      );
    }

    if (error.type == DioExceptionType.connectionError) {
      return const ApiException(
        'Tidak dapat terhubung ke server. Periksa koneksi internetmu.',
      );
    }

    return switch (status) {
      400 => ApiException(
        serverMsg ?? 'Data yang dikirim tidak valid. Periksa kembali isianmu.',
        statusCode: 400,
      ),
      401 => ApiException(
        serverMsg ?? 'Sesi berakhir atau email/password salah. Silakan masuk ulang.',
        statusCode: 401,
      ),
      403 => ApiException(
        serverMsg ?? 'Akun ini tidak memiliki akses ke fitur Kelompok 4.',
        statusCode: 403,
      ),
      404 => ApiException(
        serverMsg ?? 'Data yang diminta tidak ditemukan.',
        statusCode: 404,
      ),
      409 => ApiException(
        serverMsg ?? 'Terjadi konflik data. Silakan muat ulang dan coba lagi.',
        statusCode: 409,
      ),
      _ => ApiException(
        serverMsg ?? 'Terjadi kendala pada server. Coba lagi beberapa saat.',
        statusCode: status,
      ),
    };
  }

  return const ApiException('Terjadi kesalahan tak terduga. Silakan coba lagi.');
}

String? _extractServerMessage(dynamic data) {
  if (data is Map<String, dynamic>) {
    final msg = data['message'];
    if (msg is String && msg.trim().isNotEmpty) return msg.trim();
    final err = data['error'];
    if (err is String && err.trim().isNotEmpty) return err.trim();
    if (err is Map<String, dynamic>) {
      final nested = err['message'];
      if (nested is String && nested.trim().isNotEmpty) return nested.trim();
    }
  }
  return null;
}
