import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class TranslationService {
  TranslationService();

  static final String _baseUrl = kIsWeb
      ? 'http://localhost:5000/api'
      : 'http://10.0.2.2:5000/api';

  Future<String> translate({
    required String text,
    required String inputLanguage,
    required String outputLanguage,
  }) async {
    if (text.trim().isEmpty) return '';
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
      throw Exception(
        'Translate API failed (${response.statusCode}): ${response.body}',
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final translatedText = (data['translatedText'] ?? '').toString().trim();
    if (translatedText.isEmpty) {
      throw Exception('Translation API returned empty translatedText.');
    }
    return translatedText;
  }

  Future<String> detectLanguage({required String text}) async {
    if (text.trim().isEmpty) return 'English';

    final response = await http.post(
      Uri.parse('$_baseUrl/detect-language'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'text': text}),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Detect language API failed (${response.statusCode}): ${response.body}',
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final language = (data['language'] ?? '').toString().trim();
    if (language.isEmpty) {
      throw Exception('Detect language API returned empty language.');
    }
    return language;
  }
}
