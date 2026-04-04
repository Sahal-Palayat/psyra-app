import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:psyra/constants/api_constants.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
// Handles Api calls to find the tree growth in landing page

class MoodServices{
    static String get baseUrl => dotenv.env['NEXT_PUBLIC_API_URL']!;
    static const String userId = "PSYRA_USER";
    static Future<Map<String,dynamic>> fetchJournal() async{
        final url = Uri.parse("$baseUrl/mood-track/$userId");
        final response = await http.get(url);
        if (response.statusCode == 200){
          return jsonDecode(response.body);
        } else{
          throw Exception("Failed to retrieve Journal : ${response.statusCode}");
        }
    }
}