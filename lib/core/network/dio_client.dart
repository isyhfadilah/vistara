import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/app_config.dart';
import '../storage/token_storage.dart';

class DioClient {
  DioClient({
    required TokenStorage tokenStorage,
    VoidCallback? onUnauthorized,
  }) : dio = Dio(_options) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final isLoginPath = options.path.endsWith('/auth/login');
          if (!isLoginPath) {
            final token = await tokenStorage.readToken();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final isLoginPath = error.requestOptions.path.endsWith('/auth/login');
          if (error.response?.statusCode == 401 && !isLoginPath) {
            await tokenStorage.clearToken();
            onUnauthorized?.call();
          }
          handler.next(error);
        },
      ),
    );
  }

  final Dio dio;

  static final _options = BaseOptions(
    baseUrl: AppConfig.apiBaseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
    headers: const {'Accept': 'application/json'},
  );
}

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return const TokenStorage(FlutterSecureStorage());
});

final unauthorizedSignalProvider = Provider<ValueNotifier<int>>((ref) {
  final notifier = ValueNotifier<int>(0);
  ref.onDispose(notifier.dispose);
  return notifier;
});

final dioClientProvider = Provider<DioClient>((ref) {
  final storage = ref.watch(tokenStorageProvider);
  final signal = ref.watch(unauthorizedSignalProvider);
  return DioClient(
    tokenStorage: storage,
    onUnauthorized: () => signal.value++,
  );
});
