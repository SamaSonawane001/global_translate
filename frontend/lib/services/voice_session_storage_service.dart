import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class VoiceHistoryItem {
  VoiceHistoryItem({
    required this.originalText,
    required this.translatedText,
    required this.inputLanguage,
    required this.outputLanguage,
    required this.timestampIso,
  });

  final String originalText;
  final String translatedText;
  final String inputLanguage;
  final String outputLanguage;
  final String timestampIso;

  Map<String, dynamic> toJson() => {
        'originalText': originalText,
        'translatedText': translatedText,
        'inputLanguage': inputLanguage,
        'outputLanguage': outputLanguage,
        'timestampIso': timestampIso,
      };

  factory VoiceHistoryItem.fromJson(Map<String, dynamic> json) {
    return VoiceHistoryItem(
      originalText: json['originalText']?.toString() ?? '',
      translatedText: json['translatedText']?.toString() ?? '',
      inputLanguage: json['inputLanguage']?.toString() ?? 'English',
      outputLanguage: json['outputLanguage']?.toString() ?? 'Hindi',
      timestampIso: json['timestampIso']?.toString() ?? DateTime.now().toIso8601String(),
    );
  }
}

class VoiceSessionStorageService {
  static const String _defaultInputKey = 'voice.default.input.language';
  static const String _defaultOutputKey = 'voice.default.output.language';
  static const String _historyKey = 'voice.translation.history';
  static const int _maxHistoryItems = 50;

  Future<String?> getDefaultInputLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_defaultInputKey);
  }

  Future<String?> getDefaultOutputLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_defaultOutputKey);
  }

  Future<void> saveDefaultLanguages({
    required String inputLanguage,
    required String outputLanguage,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_defaultInputKey, inputLanguage);
    await prefs.setString(_defaultOutputKey, outputLanguage);
  }

  Future<List<VoiceHistoryItem>> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_historyKey);
    if (raw == null || raw.isEmpty) return [];

    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];

    return decoded
        .whereType<Map>()
        .map((item) => item.map((key, value) => MapEntry('$key', value)))
        .map(VoiceHistoryItem.fromJson)
        .toList();
  }

  Future<void> addHistoryItem(VoiceHistoryItem item) async {
    final prefs = await SharedPreferences.getInstance();
    final history = await loadHistory();
    history.insert(0, item);
    if (history.length > _maxHistoryItems) {
      history.removeRange(_maxHistoryItems, history.length);
    }

    final payload = jsonEncode(history.map((e) => e.toJson()).toList());
    await prefs.setString(_historyKey, payload);
  }

  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_historyKey);
  }
}
