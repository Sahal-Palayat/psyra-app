import 'package:flutter_secure_storage/flutter_secure_storage.dart';
class StorageService {
  final storage = const FlutterSecureStorage();
  Future<void> saveToken(String token)async{
    await storage.write(key:'accessToken',value: token);
  }
  Future<String?> getToken()async{
    return await storage.read(key: 'accessToken');
  }
  Future<void> clearToken()async{
    await storage.delete(key: 'accessToken');
  }
}