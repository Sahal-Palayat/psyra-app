import 'package:dio/dio.dart';
class ApiClient {
  final Dio dio;
  ApiClient()
    :dio = Dio(
      BaseOptions(baseUrl: "http://localhost:3000",
      headers: {
        "Content-Type":"Application/json",
      },),

    );
}