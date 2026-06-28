import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileProvider extends ChangeNotifier {
  static const String _nameKey = 'profile_name';
  static const String _emailKey = 'profile_email';
  static const String _contactKey = 'profile_contact';

  String _name = 'Shopaholic User';
  String _email = 'shopaholic@swiftshop.com';
  String _contact = '+1 234 567 890';
  bool _isLoading = false;

  String get name => _name;
  String get email => _email;
  String get contact => _contact;
  bool get isLoading => _isLoading;

  ProfileProvider() {
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    _name = prefs.getString(_nameKey) ?? 'Shopaholic User';
    _email = prefs.getString(_emailKey) ?? 'shopaholic@swiftshop.com';
    _contact = prefs.getString(_contactKey) ?? '+1 234 567 890';
    notifyListeners();
  }

  Future<bool> saveProfile(String name, String email, String contact) async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_nameKey, name.trim());
      await prefs.setString(_emailKey, email.trim());
      await prefs.setString(_contactKey, contact.trim());

      _name = name.trim();
      _email = email.trim();
      _contact = contact.trim();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
