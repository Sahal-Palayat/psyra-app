import 'package:dio/dio.dart';
import '../../../core/services/api_client_services.dart';
import 'journal_model.dart';

class JournalService {
  final Dio dio;
  JournalService() : dio = ApiClient.dio;
  Future<void> createEntry(JournalEntry entry,String token) async{
    await dio.post(
      "/mood-track-app",
      data:entry.toJson(),
      options:Options(
        headers:{
          "Authorization":"Bearer $token",
        },
      ),
    );
  }
  Future<List<JournalEntry>>getEntries(String token)async{
    final response = await dio.get(
      "/mood-track-app",
      options:Options(
        headers: {
        "Authorization":"Bearer $token",
        },
      ),
    );
    return (response.data as List)
      .map((e)=>JournalEntry.fromJson(e))
      .toList();
  }
  getName(String token)async{
    final response = await dio.get(
      "/mood-track-app/getName",
      options: Options(
        headers: {
          "Authorization":"Bearer $token",
        },
      ),
    );
    return response.data['name'];
  }
}