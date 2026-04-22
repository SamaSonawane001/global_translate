import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static final String _backendBaseUrl = kIsWeb
      ? 'http://localhost:5000'
      : 'http://10.0.2.2:5000';

  static const String _tokenKey = 'auth_token';

  // Send OTP API
  static Future<void> sendOTP(String phone) async {
    try {
      final response = await http.post(
        Uri.parse('$_backendBaseUrl/api/auth/send-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone': '+91$phone'}),
      );

      if (response.statusCode != 200) {
        String message = 'Failed to send OTP';
        try {
          final data = jsonDecode(response.body) as Map<String, dynamic>;
          message = data['message']?.toString() ?? message;
        } catch (_) {}
        throw Exception(message);
      }
    } catch (e) {
      throw Exception('Network error: ${e.toString()}');
    }
  }

  // Verify OTP API
  static Future<String> verifyOTP(String phone, String otp) async {
    try {
      final response = await http.post(
        Uri.parse('$_backendBaseUrl/api/auth/verify-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone': '+91$phone', 'otp': otp}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final token = data['token']?.toString();
        
        if (token != null) {
          // Store token in localStorage (SharedPreferences)
          await _saveToken(token);
          return token;
        } else {
          throw Exception('Token not received from server');
        }
      } else {
        String message = 'OTP verification failed';
        try {
          final data = jsonDecode(response.body) as Map<String, dynamic>;
          message = data['message']?.toString() ?? message;
        } catch (_) {}
        throw Exception(message);
      }
    } catch (e) {
      throw Exception('Network error: ${e.toString()}');
    }
  }

  // Save token to localStorage
  static Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  // Get token from localStorage
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // Check if user is logged in
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // Logout - remove token
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  // Clear all data (for complete logout)
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
