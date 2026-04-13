// lib/core/services/api_client_services.dart
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'storage_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
class ApiClient {
  static late Dio _dio;
  static StorageService? _storage;
  
  static Future<void> init() async {
    _storage = await StorageService.getInstance();
    final baseUrl = dotenv.env['NEXT_PUBLIC_API_URL'] ??'https://kochimetrocalc.me';
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl, // For Android emulator, use 10.0.2.2 for localhost
      // For physical device, use your computer's IP address
      // baseUrl: 'http://192.168.1.100:3000',
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
      },
    ));
    
    // Add interceptor for token
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage?.getAccessToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          // Try to refresh token
          final newToken = await _refreshToken();
          if (newToken != null) {
            error.requestOptions.headers['Authorization'] = 'Bearer $newToken';
            final retryResponse = await _dio.fetch(error.requestOptions);
            return handler.resolve(retryResponse);
          }
        }
        return handler.next(error);
      },
    ));
  }
  
  static Future<String?> _refreshToken() async {
    try {
      final refreshToken = await _storage?.getRefreshToken();
      if (refreshToken == null) return null;
      
      final response = await _dio.post('/auth/refresh', data: {
        'refreshToken': refreshToken,
      });
      
      if (response.data['success'] == true) {
        final newAccessToken = response.data['data']['accessToken'];
        await _storage?.saveAccessToken(newAccessToken);
        return newAccessToken;
      }
    } catch (e) {
      if (kDebugMode) {
        print("Refresh token error: $e");
      }
    }
    return null;
  }
  
  static Dio get dio => _dio;
}