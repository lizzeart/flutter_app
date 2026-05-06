// lib/services/auth_service.dart
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'api_service.dart';

class AuthService {
  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final data = await ApiService.post("login", {
        "email": email,
        "password": password,
      });

      if (data['token'] != null) {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString("token", data['token']);
        
        // Simpan data lokal
        await prefs.setString("name", data['user']['name'].toString());
        await prefs.setString("email", data['user']['email'].toString());
        await prefs.setString("npm", data['user']['npm'].toString());
        
        return {'success': true};
      }
      return {'success': false, 'message': data['message'] ?? 'Login gagal'};
    } catch (e) {
      return {'success': false, 'message': 'Gagal terhubung ke server'};
    }
  }

  static Future<Map<String, dynamic>> register(String name, String email, String npm, String password) async {
    try {
      final data = await ApiService.post("register", {
        "name": name,
        "email": email,
        "npm": npm,
        "password": password,
      });
      
      if (data['message'] == 'Register berhasil') {
        return {'success': true};
      }
      return {'success': false, 'message': data['message'] ?? 'Register gagal'};
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan jaringan'};
    }
  }

  static Future<String?> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString("token");
  }

  static Future<User?> getUser() async {
    final data = await ApiService.get("me");
    if (data != null && data['email'] != null) {
       return User.fromJson(data);
    }
    return null;
  }

  static Future<Map<String, String?>> getLocalUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return {
      "name": prefs.getString("name"),
      "email": prefs.getString("email"),
      "npm": prefs.getString("npm"),
    };
  }

  static Future logout() async {
    await ApiService.delete("logout");
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}