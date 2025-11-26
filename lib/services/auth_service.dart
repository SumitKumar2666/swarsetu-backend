import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../models/user.dart';
import 'api_service.dart';

class AuthService {
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConfig.TOKEN_KEY, token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConfig.TOKEN_KEY);
  }

  static Future<void> saveUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConfig.USER_KEY, jsonEncode(user.toJson()));
  }

  static Future<User?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(AppConfig.USER_KEY);
    if (userJson != null) {
      return User.fromJson(jsonDecode(userJson));
    }
    return null;
  }

  static Future<void> clearAuth() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConfig.TOKEN_KEY);
    await prefs.remove(AppConfig.USER_KEY);
  }

  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null;
  }

  static Future<Map<String, dynamic>> signup({
    required String name,
    required String username,
    required String email,
    required String password,
    required String preferredLanguage,
  }) async {
    final result = await ApiService.signup(
      name: name,
      username: username,
      email: email,
      password: password,
      preferredLanguage: preferredLanguage,
    );

    if (result['success'] == true) {
      final userData = result['data'];
      final user = User.fromJson(userData);
      await saveUser(user);

      // Auto-login after signup
      final loginResult = await login(email: email, password: password);
      return loginResult;
    }

    return result;
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final result = await ApiService.login(email: email, password: password);

    if (result['success'] == true) {
      final data = result['data'];
      final token = data['access_token'];

      if (token != null) {
        await saveToken(token);

        // Fetch user details if not in response
        // For now, we'll create a basic user object from email
        // In production, you should have a /me endpoint to fetch user details
        final user = User(
          id: '',
          name: email.split('@')[0],
          username: email.split('@')[0],
          email: email,
          preferredLanguage: 'en',
        );
        await saveUser(user);
      }

      return {
        'success': true,
        'token': token,
      };
    }

    return result;
  }

  static Future<void> logout() async {
    await clearAuth();
  }
}
