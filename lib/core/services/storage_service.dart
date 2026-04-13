// lib/core/services/storage_service.dart
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userIdKey = 'user_id';
  
  static StorageService? _instance;
  late SharedPreferences _prefs;
  
  // Private constructor
  StorageService._internal();
  
  // Singleton instance
  static Future<StorageService> getInstance() async {
    if (_instance == null) {
      _instance = StorageService._internal();
      await _instance!._init();
    }
    return _instance!;
  }
  
  Future<void> _init() async {
    _prefs = await SharedPreferences.getInstance();
  }
  
  Future<void> saveTokens({required String accessToken, required String refreshToken, String? userId}) async {
    await _prefs.setString(_accessTokenKey, accessToken);
    await _prefs.setString(_refreshTokenKey, refreshToken);
    if (userId != null) {
      await _prefs.setString(_userIdKey, userId);
    }
  }
  
  Future<String?> getAccessToken() async {
    return _prefs.getString(_accessTokenKey);
  }
  
  Future<String?> getRefreshToken() async {
    return _prefs.getString(_refreshTokenKey);
  }
  
  Future<String?> getUserId() async {
    return _prefs.getString(_userIdKey);
  }
  
  Future<void> saveAccessToken(String token) async {
    await _prefs.setString(_accessTokenKey, token);
  }
  
  Future<void> clearToken() async {
    await _prefs.remove(_accessTokenKey);
    await _prefs.remove(_refreshTokenKey);
    await _prefs.remove(_userIdKey);
  }
}