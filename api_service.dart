import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiService {
  // Ganti dengan IP VPS kamu
  static const String baseUrl = 'http://YOUR_VPS_IP:3000';
  static const _storage = FlutterSecureStorage();

  static Future<String?> _getToken() async {
    return await _storage.read(key: 'crass_token');
  }

  static Map<String, String> _headers(String? token) => {
    'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  // GET request
  static Future<Map<String, dynamic>> get(String endpoint) async {
    final token = await _getToken();
    final response = await http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: _headers(token),
    ).timeout(const Duration(seconds: 15));
    return json.decode(response.body);
  }

  // POST request
  static Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> body) async {
    final token = await _getToken();
    final response = await http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: _headers(token),
      body: json.encode(body),
    ).timeout(const Duration(seconds: 15));
    return json.decode(response.body);
  }

  // DELETE request
  static Future<Map<String, dynamic>> delete(String endpoint) async {
    final token = await _getToken();
    final response = await http.delete(
      Uri.parse('$baseUrl$endpoint'),
      headers: _headers(token),
    ).timeout(const Duration(seconds: 15));
    return json.decode(response.body);
  }

  // PATCH request
  static Future<Map<String, dynamic>> patch(String endpoint, Map<String, dynamic> body) async {
    final token = await _getToken();
    final response = await http.patch(
      Uri.parse('$baseUrl$endpoint'),
      headers: _headers(token),
      body: json.encode(body),
    ).timeout(const Duration(seconds: 15));
    return json.decode(response.body);
  }

  // Health check - cek apakah server online
  static Future<bool> isServerOnline() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/ping'),
      ).timeout(const Duration(seconds: 5));
      final data = json.decode(response.body);
      return data['success'] == true;
    } catch (e) {
      return false;
    }
  }
}
