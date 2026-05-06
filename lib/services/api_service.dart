// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class ApiService {
  // Ganti sesuai environment (10.0.2.2 untuk emulator Android)
  static const String baseUrl = "http://10.0.2.2:8000/api";

  static Future<Map<String, String>> headers() async {
    String? token = await AuthService.getToken();
    return {
      "Authorization": "Bearer $token",
      "Accept": "application/json",
      "Content-Type": "application/json", // Ditambahkan untuk Laravel
    };
  }

  static Future post(String endpoint, Map data) async {
    final response = await http.post(
      Uri.parse("$baseUrl/$endpoint"),
      headers: {"Accept": "application/json"},
      body: data,
    );
    return jsonDecode(response.body);
  }

  static Future get(String endpoint) async {
    final response = await http.get(
      Uri.parse("$baseUrl/$endpoint"),
      headers: await headers(),
    );
    return jsonDecode(response.body);
  }

  static Future delete(String endpoint) async {
    final response = await http.delete(
      Uri.parse("$baseUrl/$endpoint"),
      headers: await headers(),
    );
    return jsonDecode(response.body);
  }
}