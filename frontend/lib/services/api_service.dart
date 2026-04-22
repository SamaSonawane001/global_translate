import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static final String _baseUrl = kIsWeb
      ? 'http://localhost:5000/api'
      : 'http://10.0.2.2:5000/api';

  Future<String> aiChat({
    required String message,
    required String language,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/chat/ai'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'message': message,
        'language': language,
        'selectedLanguage': language,
      }),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      String messageText = 'AI chat failed (${response.statusCode}).';
      try {
        final parsed = jsonDecode(response.body);
        if (parsed is Map && parsed['message'] != null) {
          messageText = parsed['message'].toString();
        }
      } catch (_) {}
      throw Exception(messageText);
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final reply = (data['reply'] ?? '').toString().trim();
    if (reply.isEmpty) {
      throw Exception('AI chat returned empty reply.');
    }
    return reply;
  }

  Future<String> translate({
    required String text,
    required String inputLanguage,
    required String outputLanguage,
  }) async {
    if (inputLanguage.toLowerCase() == outputLanguage.toLowerCase()) {
      return text;
    }

    final response = await http.post(
      Uri.parse('$_baseUrl/translate'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'text': text,
        'inputLanguage': inputLanguage,
        'outputLanguage': outputLanguage,
      }),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Translate failed (${response.statusCode}): ${response.body}');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final translatedText = (data['translatedText'] ?? '').toString().trim();
    if (translatedText.isEmpty) {
      throw Exception('Translate returned empty translatedText.');
    }
    return translatedText;
  }
}
