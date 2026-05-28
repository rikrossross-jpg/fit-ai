// lib/services/auth_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../models/user.dart';

class AuthService {
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user_json';

  static Uri _u(String path) => Uri.parse('${ApiConfig.apiBaseUrl}$path');

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> _saveSession(String token, Map<String, dynamic> userJson) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    final user = User.fromApiJson(userJson);
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  static Future<void> _saveUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  static Future<bool> register(String email, String password) async {
    try {
      final res = await http.post(
        _u('/api/auth/register'),
        headers: {'Content-Type': 'application/json; charset=utf-8'},
        body: jsonEncode({'email': email.trim(), 'password': password}),
      );
      if (res.statusCode != 201) {
        return false;
      }
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final token = data['token'] as String?;
      final user = data['user'] as Map<String, dynamic>?;
      if (token == null || user == null) return false;
      await _saveSession(token, user);
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<User?> login(String email, String password) async {
    try {
      final res = await http.post(
        _u('/api/auth/login'),
        headers: {'Content-Type': 'application/json; charset=utf-8'},
        body: jsonEncode({'email': email.trim(), 'password': password}),
      );
      if (res.statusCode != 200) {
        return null;
      }
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final token = data['token'] as String?;
      final user = data['user'] as Map<String, dynamic>?;
      if (token == null || user == null) return null;
      await _saveSession(token, user);
      return User.fromApiJson(user);
    } catch (_) {
      return null;
    }
  }

  static Future<User?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey);
      final raw = prefs.getString(_userKey);
      if (token == null || raw == null) {
        return null;
      }

      final res = await http.get(
        _u('/api/me'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      if (res.statusCode == 200) {
        final user = User.fromApiJson(
          jsonDecode(res.body) as Map<String, dynamic>,
        );
        await _saveUser(user);
        return user;
      }
      if (res.statusCode == 401) {
        await logout();
        return null;
      }
      return User.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      try {
        final prefs = await SharedPreferences.getInstance();
        final raw = prefs.getString(_userKey);
        if (raw == null) return null;
        return User.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        return null;
      }
    }
  }

  static Future<bool> updateUser(User user) async {
    try {
      final token = await getToken();
      if (token == null) return false;

      final body = <String, dynamic>{};
      if (user.height != null) body['height'] = user.height;
      if (user.weight != null) body['weight'] = user.weight;
      if (user.gender != null) body['gender'] = user.gender;
      if (user.goal != null) body['goal'] = user.goal;

      final res = await http.patch(
        _u('/api/me'),
        headers: {
          'Content-Type': 'application/json; charset=utf-8',
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      );
      if (res.statusCode != 200) {
        return false;
      }
      final updated = User.fromApiJson(
        jsonDecode(res.body) as Map<String, dynamic>,
      );
      await _saveUser(updated);
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }
}
