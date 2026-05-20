import 'package:dio/dio.dart';

import '../config.dart';

class ApiClient {
  ApiClient._()
      : dio = Dio(
          BaseOptions(
            baseUrl: AppConfig.apiBaseUrl,
            connectTimeout: const Duration(seconds: 5),
            receiveTimeout: const Duration(seconds: 8),
            sendTimeout: const Duration(seconds: 5),
            headers: const {'Accept': 'application/json'},
          ),
        ) {
    dio.interceptors.add(
      LogInterceptor(
        requestBody: false,
        responseBody: false,
        requestHeader: false,
        responseHeader: false,
      ),
    );
  }

  final Dio dio;

  static final ApiClient instance = ApiClient._();
}

