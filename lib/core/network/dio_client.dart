import 'package:dio/dio.dart';

import '../config/app_config.dart';

class DioClient {
  DioClient() : dio = Dio(_options);

  final Dio dio;

  static final _options = BaseOptions(
    baseUrl: AppConfig.apiBaseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
    headers: const {'Accept': 'application/json'},
  );
}
