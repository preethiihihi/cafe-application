import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  late Dio _dio;

  ApiService._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl:
            'https://nanci-uninthralled-discordantly.ngrok-free.dev', //http://10.0.2.2:8080 ,,, https://nanci-uninthralled-discordantly.ngrok-free.dev
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 60),
        headers: {
          'ngrok-skip-browser-warning': 'true',
          'Content-Type': 'application/json',
        },
      ),
    );

    // ✅ Add clean logging for API endpoints in Debug Mode
    if (kDebugMode) {
      _dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            print("🚀 API REQUEST: ${options.method} ${options.path}");
            return handler.next(options);
          },
          onResponse: (response, handler) {
            print(
              "✅ API RESPONSE: ${response.statusCode} ${response.requestOptions.path}",
            );
            return handler.next(response);
          },
          onError: (DioException e, handler) {
            print(
              "❌ API ERROR: ${e.response?.statusCode} ${e.requestOptions.path} error - ${e.response?.data}",
            );
            return handler.next(e);
          },
        ),
      );
    }
  }

  Future<Response> get(
    String url, {
    Map<String, dynamic>? queryParameters,
  }) async {
    return await _dio.get(url, queryParameters: queryParameters);
  }

  Future<Response> post(
    String url, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return await _dio.post(
      url,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  Future<Response> put(
    String url,
    dynamic data, {
    Map<String, dynamic>? queryParameters,
  }) async {
    return await _dio.put(url, data: data, queryParameters: queryParameters);
  }

  Future<Response> delete(String url) async {
    return await _dio.delete(url);
  }
}
