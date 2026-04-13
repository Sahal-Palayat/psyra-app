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
      final response = await dio.post('/auth/send-login-otp', data: {
        'email': email,
      });
      
      if (response.data['success'] != true) {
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
      final response = await dio.post('/auth/verify-login-otp', data: {
        'email': email,
        'otp': otp,
      });
      
      if (response.data['success'] == true) {
        return response.data['data'];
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
      final response = await dio.post('/auth/send-signup-otp', data: {
        'name': name,
        'email': email,
        'phone': phone,
      });
      
      if (response.data['success'] != true) {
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
      final response = await dio.post('/auth/verify-signup-otp', data: {
        'email': email,
        'otp': otp,
      });
      
      if (response.data['success'] == true) {
        return response.data['data'];
      } else {
        throw Exception(response.data['message'] ?? 'Failed to verify OTP');
      }
    } catch (e) {
      throw Exception('Failed to verify OTP: $e');
    }
  }
}