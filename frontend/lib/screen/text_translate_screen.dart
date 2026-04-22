import 'package:flutter/material.dart';
import '../data/language_catalog.dart';
import '../services/translation_service.dart';
import '../services/tts_service.dart';

class TextTranslateScreen extends StatefulWidget {
  const TextTranslateScreen({super.key});

  @override
  State<TextTranslateScreen> createState() => _TextTranslateScreenState();
}

class _TextTranslateScreenState extends State<TextTranslateScreen> {
  final TextEditingController _textController = TextEditingController();
  final TranslationService _translationService = TranslationService();
  final TtsService _ttsService = TtsService();

  String _inputLanguage = 'English';
  String _outputLanguage = 'Hindi';
  String _translatedText = '';
  String _errorMessage = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _ttsService.initialize();
  }

  @override
  void dispose() {
    _textController.dispose();
    _ttsService.stop();
    super.dispose();
  }

  Future<void> _translate() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final translated = await _translationService.translate(
        text: text,
        inputLanguage: _inputLanguage,
        outputLanguage: _outputLanguage,
      );
      if (!mounted) return;
      setState(() => _translatedText = translated);
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.toString());
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _speakTranslated() async {
    if (_translatedText.trim().isEmpty) return;
    final locale = LanguageCatalog.localeOf(_outputLanguage);
    await _ttsService.speak(text: _translatedText, locale: locale);
  }

  void _swapLanguages() {
    setState(() {
      final previousInput = _inputLanguage;
      _inputLanguage = _outputLanguage;
      _outputLanguage = previousInput;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF060A1E),
      appBar: AppBar(
        title: const Text('Text Translation'),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0B1230), Color(0xFF050816)],
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildDarkCard(
                          child: TextField(
                            controller: _textController,
                            maxLines: 5,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              hintText: 'Input language',
                              hintStyle: TextStyle(color: Color(0xFF7F89AD)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _buildLanguageDropdown(
                                label: 'Input',
                                value: _inputLanguage,
                                onChanged: (value) => setState(() => _inputLanguage = value),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildLanguageDropdown(
                                label: 'Output',
                                value: _outputLanguage,
                                onChanged: (value) => setState(() => _outputLanguage = value),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFF171D3A),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: IconButton(
                                onPressed: _swapLanguages,
                                icon: const Icon(Icons.swap_vert, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF5C64FF), Color(0xFF4F39F6)],
                            ),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _translate,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Text('Translate', style: TextStyle(color: Colors.white)),
                          ),
                        ),
                        const SizedBox(height: 14),
                        _buildDarkCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Output',
                                style: TextStyle(color: Color(0xFF7F89AD)),
                              ),
                              const SizedBox(height: 8),
                              SelectableText(
                                _translatedText.isEmpty
                                    ? 'Translation will appear here...'
                                    : _translatedText,
                                style: const TextStyle(color: Colors.white, fontSize: 15),
                              ),
                            ],
                          ),
                        ),
                        if (_errorMessage.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(
                            _errorMessage,
                            style: const TextStyle(color: Color(0xFFFF8A8A)),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: CircleAvatar(
                    radius: 22,
                    backgroundColor: const Color(0xFF5C64FF),
                    child: IconButton(
                      onPressed: _translatedText.isEmpty ? null : _speakTranslated,
                      icon: const Icon(Icons.arrow_forward_rounded, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageDropdown({
    required String label,
    required String value,
    required ValueChanged<String> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xFF7F89AD)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        fillColor: const Color(0xFF171D3A),
        filled: true,
        isDense: true,
      ),
      dropdownColor: const Color(0xFF171D3A),
      style: const TextStyle(color: Colors.white),
      items: LanguageCatalog.all
          .map((lang) => DropdownMenuItem(value: lang.name, child: Text(lang.name)))
          .toList(),
      onChanged: (nextValue) {
        if (nextValue == null) return;
        onChanged(nextValue);
      },
    );
  }

  Widget _buildDarkCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF171D3A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF283058)),
      ),
      child: child,
    );
  }
}
