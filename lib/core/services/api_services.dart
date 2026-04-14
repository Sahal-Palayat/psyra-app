// lib/core/services/auth_services.dart
import 'package:dio/dio.dart';
import 'api_client_services.dart';

class AuthService {
  late final Dio dio;
  
  AuthService() {
    dio = ApiClient.dio;
  }
  
  Future<void> sendLoginOtp({required String email}) async {
    try {
      final response = await dio.post('/user/login', data: {
        'email': email,
      });
      
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(response.data['message'] ?? 'Failed to send OTP');
      }
    } catch (e) {
      throw Exception('Failed to send OTP: $e');
    }
  }
  
  Future<Map<String, dynamic>> verifyLoginOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final response = await dio.post('/user-login/verify', data: {
        'email': email,
        'otp': otp,
      });
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        return response.data;
      } else {
        throw Exception(response.data['message'] ?? 'Failed to verify OTP');
      }
    } catch (e) {
      throw Exception('Failed to verify OTP: $e');
    }
  }
  
  Future<void> sendSignupOtp({
    required String name,
    required String email,
    required String phone,
  }) async {
    try {
      final response = await dio.post('/user-signup', data: {
        'name': name,
        'email': email,
        'phone': phone,
      });
      
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(response.data['message'] ?? 'Failed to send OTP');
      }
    } catch (e) {
      throw Exception('Failed to send OTP: $e');
    }
  }
  
  Future<Map<String, dynamic>> verifySignupOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final response = await dio.post('/user-signup/verify', data: {
        'email': email,
        'otp': otp,
      });
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        return response.data;
      } else {
        throw Exception(response.data['message'] ?? 'Failed to verify OTP');
      }
    } catch (e) {
      throw Exception('Failed to verify OTP: $e');
    }
  }
}