import 'package:flutter_secure_storage/flutter_secure_storage.dart';
class StorageService {
  final storage = const FlutterSecureStorage();
  Future<void> saveTokens({required String accessToken, required String refreshToken}) async {
    await storage.write(key: 'accessToken', value: accessToken);
    await storage.write(key: 'refreshToken', value: refreshToken);
  }
  Future<String?>getToken()async{
    return await storage.read(key:'accessToken');
  }
  Future<String?> getRefreshToken()async{
    return await storage.read(key:'refreshToken');
  }
  Future<void> clearToken()async{
    await storage.deleteAll();
  }
}
