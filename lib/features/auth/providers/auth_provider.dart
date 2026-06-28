import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  static const String _authSessionKey = 'is_logged_in';

  bool _isAuthenticated = false;
  bool _isLoading = false;
  String? _errorMessage;

  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Simple validation helpers
  static bool isValidEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(email);
  }

  static bool isValidPassword(String password) {
    return password.length >= 6;
  }

  Future<bool> checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _isAuthenticated = prefs.getBool(_authSessionKey) ?? false;
    return _isAuthenticated;
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    // Simulate network delay for mock login
    await Future.delayed(const Duration(milliseconds: 1200));

    if (!isValidEmail(email)) {
      _isLoading = false;
      _errorMessage = 'Please enter a valid email address.';
      notifyListeners();
      return false;
    }

    if (!isValidPassword(password)) {
      _isLoading = false;
      _errorMessage = 'Password must be at least 6 characters.';
      notifyListeners();
      return false;
    }

    // Success (Mock credentials)
    _isAuthenticated = true;
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();

    // Persist login session
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_authSessionKey, true);

    return true;
  }

  void logout() async {
    _isAuthenticated = false;
    _errorMessage = null;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_authSessionKey, false);
  }
}
