import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../models/user.dart';

class ApiService {
  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConfig.TOKEN_KEY);
  }

  static Future<Map<String, String>> _getHeaders({bool requiresAuth = false}) async {
    final headers = {
      'Content-Type': 'application/json',
    };

    if (requiresAuth) {
      final token = await _getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  static Future<Map<String, dynamic>> signup({
    required String name,
    required String username,
    required String email,
    required String password,
    required String preferredLanguage,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConfig.API_BASE_URL}${AppConfig.SIGNUP_ENDPOINT}'),
        headers: await _getHeaders(),
        body: jsonEncode({
          'name': name,
          'username': username,
          'email': email,
          'password': password,
          'preferredLanguage': preferredLanguage,
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return {
          'success': true,
          'data': jsonDecode(response.body),
        };
      } else {
        return {
          'success': false,
          'message': jsonDecode(response.body)['message'] ?? 'Signup failed',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConfig.API_BASE_URL}${AppConfig.LOGIN_ENDPOINT}'),
        headers: await _getHeaders(),
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'data': jsonDecode(response.body),
        };
      } else {
        return {
          'success': false,
          'message': jsonDecode(response.body)['message'] ?? 'Login failed',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  static Future<List<Language>> getSupportedLanguages() async {
    try {
      final response = await http.get(
        Uri.parse('${AppConfig.API_BASE_URL}${AppConfig.SUPPORTED_LANGUAGES_ENDPOINT}'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final languages = (data['languages'] as List)
            .map((lang) => Language.fromJson(lang))
            .toList();
        return languages;
      } else {
        return [];
      }
    } catch (e) {
      print('Error fetching languages: $e');
      return [];
    }
  }

  static Future<User?> getUserByUsername(String username) async {
    try {
      final response = await http.get(
        Uri.parse('${AppConfig.API_BASE_URL}${AppConfig.USER_BY_USERNAME_ENDPOINT}/$username'),
        headers: await _getHeaders(requiresAuth: true),
      );

      if (response.statusCode == 200) {
        return User.fromJson(jsonDecode(response.body));
      } else {
        return null;
      }
    } catch (e) {
      print('Error fetching user: $e');
      return null;
    }
  }

  static Future<List<dynamic>> getCallHistory(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('${AppConfig.API_BASE_URL}${AppConfig.CALL_HISTORY_ENDPOINT}/$userId'),
        headers: await _getHeaders(requiresAuth: true),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as List;
      } else {
        return [];
      }
    } catch (e) {
      print('Error fetching call history: $e');
      return [];
    }
  }
}
