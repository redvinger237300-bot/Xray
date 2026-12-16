import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'api_service.dart';

class AuthService extends ChangeNotifier {
  final _storage = const FlutterSecureStorage();

  Map<String, dynamic>? _currentUser;
  String? _token;
  bool _isLoading = false;

  Map<String, dynamic>? get currentUser => _currentUser;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _token != null && _currentUser != null;
  String get role => _currentUser?['role'] ?? '';

  // Init - cek apakah ada session tersimpan
  Future<void> init() async {
    _token = await _storage.read(key: 'crass_token');
    final userJson = await _storage.read(key: 'crass_user');
    if (_token != null && userJson != null) {
      _currentUser = json.decode(userJson);
    }
    notifyListeners();
  }

  // Login
  Future<Map<String, dynamic>> login(String username, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final result = await ApiService.post('/auth/login', {
        'username': username,
        'password': password,
      });

      if (result['success'] == true) {
        _token = result['token'];
        _currentUser = result['user'];

        // Simpan ke secure storage
        await _storage.write(key: 'crass_token', value: _token);
        await _storage.write(key: 'crass_user', value: json.encode(_currentUser));
        notifyListeners();
        return {'success': true};
      }

      return {'success': false, 'message': result['message']};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Logout
  Future<void> logout() async {
    _token = null;
    _currentUser = null;
    await _storage.deleteAll();
    notifyListeners();
  }

  // Cek apakah user punya akses ke fitur tertentu
  bool hasAccess(List<String> allowedRoles) {
    return allowedRoles.contains(role);
  }
}
