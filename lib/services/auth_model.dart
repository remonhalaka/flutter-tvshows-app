import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthModel extends ChangeNotifier {
  static const _tokenKey = 'auth_token';
  static const _emailKey = 'auth_email';
  static const _nameKey = 'auth_name';

  String? _token;
  String? _email;
  String? _name;

  String? get token => _token;
  String? get email => _email;
  String? get name => _name;

  bool get isAuthenticated => _token != null;

  Future<void> loadFromPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_tokenKey);
    _email = prefs.getString(_emailKey);
    _name = prefs.getString(_nameKey);
    notifyListeners();
  }

  Future<void> setAuth({
    required String token,
    required String email,
    String? name,
  }) async {
    _token = token;
    _email = email;
    _name = name;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_emailKey, email);
    if (name != null) {
      await prefs.setString(_nameKey, name);
    }
    notifyListeners();
  }

  Future<void> logout() async {
    _token = null;
    _email = null;
    _name = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_emailKey);
    await prefs.remove(_nameKey);
    notifyListeners();
  }
}
