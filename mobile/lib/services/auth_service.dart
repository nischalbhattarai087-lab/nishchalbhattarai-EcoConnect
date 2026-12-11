import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';

class AuthService {
  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';

  Future<bool> isLoggedIn() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_accessTokenKey)?.isNotEmpty ?? false;
  }

  Future<String?> getAccessToken() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_accessTokenKey);
  }

  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('${AppConfig.apiBaseUrl}/auth/login/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );

    final data = _decode(response.body);
    if (response.statusCode == 200) {
      await _saveTokens(data);
      return {'ok': true};
    }

    return {'ok': false, 'message': _errorMessage(data)};
  }

  Future<Map<String, dynamic>> register({
    required String username,
    required String firstName,
    required String email,
    required String password,
    String phone = '',
    String location = '',
  }) async {
    final response = await http.post(
      Uri.parse('${AppConfig.apiBaseUrl}/auth/register/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'first_name': firstName,
        'email': email,
        'password': password,
        'phone': phone,
        'location': location,
      }),
    );

    final data = _decode(response.body);
    if (response.statusCode == 201) {
      return {'ok': true};
    }

    return {'ok': false, 'message': _errorMessage(data)};
  }

  Future<Map<String, dynamic>?> getMe() async {
    final token = await getAccessToken();
    if (token == null) return null;

    final response = await http.get(
      Uri.parse('${AppConfig.apiBaseUrl}/auth/me/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return _decode(response.body);
    }
    return null;
  }

  Future<void> logout() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_accessTokenKey);
    await preferences.remove(_refreshTokenKey);
  }

  Future<void> _saveTokens(Map<String, dynamic> data) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_accessTokenKey, data['access'] as String);
    await preferences.setString(_refreshTokenKey, data['refresh'] as String);
  }

  Map<String, dynamic> _decode(String body) {
    if (body.isEmpty) return {};
    final decoded = jsonDecode(body);
    return decoded is Map<String, dynamic>
        ? decoded
        : <String, dynamic>{'detail': 'Unexpected server response'};
  }

  String _errorMessage(Map<String, dynamic> data) {
    if (data.isEmpty) return 'Unable to connect to the server.';
    if (data['detail'] != null) return data['detail'].toString();

    final errors = <String>[];
    data.forEach((key, value) {
      if (value is List) {
        errors.addAll(value.map((item) => item.toString()));
      } else {
        errors.add('$key: $value');
      }
    });
    return errors.isEmpty ? 'Request failed.' : errors.join('\n');
  }
}
