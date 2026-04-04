import 'package:dio/dio.dart';
class ApiService{
  final Dio dio;
  Future<Response> get(String path,{String?token}){
    return dio.get(
      options: Options(
        headers: token!=null?{'Authorization':'Bearer $token',} : {},
      ),
    );
  }
}