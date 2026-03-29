import 'dart:convert';
import 'package:http/http.dart' as http;
class AuthService{
  final String baseUrl = "https://kochimetrocalc.me";
  Future<void> sendSignupOtp({
    required String name,
    required String email,
    required String phone,
  })async {
    final res = await http.post(Uri.parse('$baseUrl/user-signup'),
    headers: {"Content-Type":"application/json"},
    body:jsonEncode({
      "name":name,
      "phone":phone,
      "email":email,
    }),
    );
    final data = jsonDecode(res.body);
    if (data['message']=="Email already exists"){
      throw Exception("Email already exists");
    }
    if (res.statusCode!=200 && res.statusCode!=201){
      throw Exception("OTP send failed");
    }
  }
  Future<Map<String,dynamic>> verifySignupOtp({
      required String email,
      required String otp,
  })async {
    final res = await http.post(Uri.parse('$baseUrl/user-signup/verify'),
    headers:{"Content-Type":"application/json"},
    body:jsonEncode({
      "email":email,
      "otp":otp,
    }),
    );
    if (res.statusCode!=200 && res.statusCode!=201){
      throw Exception("OTP verification failed");
    }
    return jsonDecode(res.body);
  }
  Future<void> sendLoginOtp({
    required String email,
  })async {
    final res = await http.post(Uri.parse('$baseUrl/user-login'),
    headers: {"Content-Type":"application/json"},
    body:jsonEncode({
      "email":email,
    }),
    );
    final data = jsonDecode(res.body);
    if (data['message']=="Account not found"){
      throw Exception("Account not found");
    }
    if (res.statusCode!=200 && res.statusCode!=201){
      throw Exception("OTP send failed");
    }
  }
  Future<Map<String,dynamic>> verifyLoginOtp({
      required String email,
      required String otp,
  })async {
    final res = await http.post(Uri.parse('$baseUrl/user-login/verify'),
    headers:{"Content-Type":"application/json"},
    body:jsonEncode({
      "email":email,
      "otp":otp,
    }),
    );
    if (res.statusCode!=200 && res.statusCode!=201){
      throw Exception("OTP verification failed");
    }
    return jsonDecode(res.body);
  }
}