import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/socket_service.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  Future<void> checkAuth() async {
    _isLoading = true;
    notifyListeners();

    final user = await AuthService.getUser();
    _user = user;

    if (_user != null) {
      try {
        await SocketService.connect();
      } catch (e) {
        print('Error connecting to socket: $e');
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> signup({
    required String name,
    required String username,
    required String email,
    required String password,
    required String preferredLanguage,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await AuthService.signup(
      name: name,
      username: username,
      email: email,
      password: password,
      preferredLanguage: preferredLanguage,
    );

    _isLoading = false;

    if (result['success'] == true) {
      await checkAuth();
      notifyListeners();
      return true;
    } else {
      _error = result['message'];
      notifyListeners();
      return false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await AuthService.login(email: email, password: password);

    _isLoading = false;

    if (result['success'] == true) {
      await checkAuth();
      notifyListeners();
      return true;
    } else {
      _error = result['message'];
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    SocketService.disconnect();
    await AuthService.logout();
    _user = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
