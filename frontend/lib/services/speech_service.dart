import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';

class SpeechService {
  final SpeechToText _speechToText = SpeechToText();
  bool _initialized = false;

  bool get isListening => _speechToText.isListening;

  Future<bool> initialize() async {
    if (_initialized) return true;
    _initialized = await _speechToText.initialize();
    return _initialized;
  }

  Future<void> startListening({
    required String localeId,
    required void Function(String text) onText,
    required void Function(bool isFinal) onStatus,
    void Function(double level)? onSoundLevel,
  }) async {
    final ok = await initialize();
    if (!ok) {
      throw Exception('Speech recognition not available on this device.');
    }

    await _speechToText.listen(
      localeId: localeId,
      listenOptions: SpeechListenOptions(partialResults: true),
      onSoundLevelChange: onSoundLevel,
      onResult: (SpeechRecognitionResult result) {
        onText(result.recognizedWords);
        onStatus(result.finalResult);
      },
    );
  }

  Future<void> stopListening() async {
    if (_speechToText.isListening) {
      await _speechToText.stop();
    }
  }
}
