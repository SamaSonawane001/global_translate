import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../data/language_catalog.dart';
import '../services/speech_service.dart';
import '../services/translation_service.dart';
import '../services/tts_service.dart';
import '../services/voice_session_storage_service.dart';
import 'voice_settings_screen.dart';

class VoiceTranslatorScreen extends StatefulWidget {
  const VoiceTranslatorScreen({super.key});

  @override
  State<VoiceTranslatorScreen> createState() => _VoiceTranslatorScreenState();
}

class _VoiceTranslatorScreenState extends State<VoiceTranslatorScreen>
    with SingleTickerProviderStateMixin {
  late final SpeechService _speechService;
  late final TtsService _ttsService;
  late final TranslationService _translationService;
  late final VoiceSessionStorageService _storageService;
  late final AnimationController _pulseController;

  String _inputLanguage = 'English';
  String _outputLanguage = 'Hindi';
  String _originalText = '';
  String _translatedText = '';
  String _errorMessage = '';
  bool _autoDetectLanguage = false;
  bool _continuousMode = false;
  bool _isProcessing = false;
  bool _isListening = false;
  double _soundLevel = 0;
  List<VoiceHistoryItem> _history = [];

  @override
  void initState() {
    super.initState();
    _speechService = SpeechService();
    _ttsService = TtsService();
    _translationService = TranslationService();
    _storageService = VoiceSessionStorageService();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..repeat(reverse: true);
    _initServices();
  }

  Future<void> _initServices() async {
    try {
      await _speechService.initialize();
      await _ttsService.initialize();
      final defaultInput = await _storageService.getDefaultInputLanguage();
      final defaultOutput = await _storageService.getDefaultOutputLanguage();
      final history = await _storageService.loadHistory();
      if (!mounted) return;
      setState(() {
        if (defaultInput != null && LanguageCatalog.byName.containsKey(defaultInput)) {
          _inputLanguage = defaultInput;
        }
        if (defaultOutput != null && LanguageCatalog.byName.containsKey(defaultOutput)) {
          _outputLanguage = defaultOutput;
        }
        _history = history;
      });
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _speechService.stopListening();
    _ttsService.stop();
    super.dispose();
  }

  Future<void> _toggleListening() async {
    setState(() => _errorMessage = '');
    if (_isListening) {
      await _speechService.stopListening();
      if (!mounted) return;
      setState(() {
        _isListening = false;
        _soundLevel = 0;
      });
      return;
    }

    try {
      final locale = LanguageCatalog.localeOf(_inputLanguage);
      await _speechService.startListening(
        localeId: locale,
        onText: (text) => setState(() => _originalText = text),
        onSoundLevel: (level) {
          if (!mounted || !_isListening) return;
          final normalized = ((level + 50) / 70).clamp(0.0, 1.0);
          setState(() => _soundLevel = normalized);
        },
        onStatus: (isFinal) async {
          if (!isFinal || _originalText.trim().isEmpty) return;
          await _translateAndSpeak();
          if (!_continuousMode) {
            await _speechService.stopListening();
            if (!mounted) return;
            setState(() {
              _isListening = false;
              _soundLevel = 0;
            });
          }
        },
      );
      setState(() {
        _isListening = true;
      });
    } catch (e) {
      setState(() {
        _isListening = false;
        _soundLevel = 0;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _translateAndSpeak() async {
    if (_originalText.trim().isEmpty) return;
    setState(() {
      _isProcessing = true;
      _errorMessage = '';
    });

    try {
      String sourceLanguage = _inputLanguage;
      if (_autoDetectLanguage) {
        sourceLanguage = await _translationService.detectLanguage(
          text: _originalText,
        );
      }

      final translated = sourceLanguage.toLowerCase() == _outputLanguage.toLowerCase()
          ? _originalText
          : await _translationService.translate(
              text: _originalText,
              inputLanguage: sourceLanguage,
              outputLanguage: _outputLanguage,
            );

      final historyItem = VoiceHistoryItem(
        originalText: _originalText,
        translatedText: translated,
        inputLanguage: sourceLanguage,
        outputLanguage: _outputLanguage,
        timestampIso: DateTime.now().toIso8601String(),
      );

      await _storageService.addHistoryItem(historyItem);
      final history = await _storageService.loadHistory();

      setState(() {
        _translatedText = translated;
        _history = history;
      });
      final outputLocale = LanguageCatalog.localeOf(_outputLanguage);
      await _ttsService.speak(text: translated, locale: outputLocale);
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  void _swapLanguages() {
    setState(() {
      final previousInput = _inputLanguage;
      _inputLanguage = _outputLanguage;
      _outputLanguage = previousInput;
    });
  }

  Future<void> _openSettings() async {
    final result = await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(
        builder: (_) => VoiceSettingsScreen(
          languages: LanguageCatalog.all.map((e) => e.name).toList(),
          currentInputLanguage: _inputLanguage,
          currentOutputLanguage: _outputLanguage,
        ),
      ),
    );

    if (result == null || !mounted) return;
    setState(() {
      _inputLanguage = result['inputLanguage']?.toString() ?? _inputLanguage;
      _outputLanguage = result['outputLanguage']?.toString() ?? _outputLanguage;
    });
  }

  Future<void> _replayHistory(VoiceHistoryItem item) async {
    try {
      final locale = LanguageCatalog.localeOf(item.outputLanguage);
      await _ttsService.speak(text: item.translatedText, locale: locale);
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.toString());
    }
  }

  Future<void> _clearHistory() async {
    await _storageService.clearHistory();
    if (!mounted) return;
    setState(() => _history = []);
  }

  @override
  Widget build(BuildContext context) {
    final isListening = _isListening;

    return Scaffold(
      backgroundColor: const Color(0xFF070D1D),
      appBar: AppBar(
        title: const Text('Voice Mode'),
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(0xFFE4ECFF),
        actions: [
          IconButton(
            onPressed: _openSettings,
            icon: const Icon(Icons.settings_rounded),
            tooltip: 'Voice settings',
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0D1631), Color(0xFF060B19)],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildLanguageHeader(),
              const SizedBox(height: 14),
              _buildFeatureToggles(),
              const SizedBox(height: 8),
              Text(
                isListening ? 'Recording ON' : 'Tap mic to start recording',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isListening ? const Color(0xFF82A9FF) : const Color(0xFF95A8D7),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 24),
              _buildMicButton(isListening),
              const SizedBox(height: 14),
              _buildWaveform(),
              const SizedBox(height: 14),
              if (_isProcessing)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 10),
                    child: CircularProgressIndicator(),
                  ),
                ),
              _buildTextCard(
                title: 'Detected Language',
                value: _originalText.isEmpty ? 'Start speaking...' : _originalText,
              ),
              const SizedBox(height: 12),
              _buildTextCard(
                title: 'Output: $_outputLanguage',
                value: _translatedText.isEmpty
                    ? 'Translation will appear here...'
                    : _translatedText,
              ),
              const SizedBox(height: 16),
              _buildPlayTranslatedButton(),
              const SizedBox(height: 14),
              _buildRecentSection(),
              if (_errorMessage.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3A1A23),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF6D2B3D)),
                  ),
                  child: Text(
                    _errorMessage,
                    style: const TextStyle(color: Color(0xFFFFB8C8)),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageSelector() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blueGrey.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildSearchableLanguageField(
                  label: 'Input Language',
                  value: _inputLanguage,
                  onPick: (value) => setState(() => _inputLanguage = value),
                ),
              ),
              IconButton(
                onPressed: _swapLanguages,
                icon: const Icon(Icons.swap_horiz_rounded),
                tooltip: 'Swap languages',
              ),
              Expanded(
                child: _buildSearchableLanguageField(
                  label: 'Output Language',
                  value: _outputLanguage,
                  onPick: (value) => setState(() => _outputLanguage = value),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureToggles() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF162343).withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF2A3A66)),
      ),
      child: Column(
        children: [
          SwitchListTile(
            value: _autoDetectLanguage,
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Auto language detection',
              style: TextStyle(color: Color(0xFFD7E4FF), fontSize: 14),
            ),
            onChanged: (value) => setState(() => _autoDetectLanguage = value),
          ),
          SwitchListTile(
            value: _continuousMode,
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Continuous conversation mode',
              style: TextStyle(color: Color(0xFFD7E4FF), fontSize: 14),
            ),
            onChanged: (value) => setState(() => _continuousMode = value),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchableLanguageField({
    required String label,
    required String value,
    required ValueChanged<String> onPick,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () async {
        final selected = await _showLanguagePicker(initialValue: value, title: label);
        if (selected != null) {
          onPick(selected);
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          suffixIcon: const Icon(Icons.search_rounded),
        ),
        child: Text(value),
      ),
    );
  }

  Future<String?> _showLanguagePicker({
    required String initialValue,
    required String title,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final searchController = TextEditingController();
        final allNames = LanguageCatalog.all.map((e) => e.name).toList();
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final query = searchController.text.trim().toLowerCase();
            final filtered = allNames
                .where((name) => name.toLowerCase().contains(query))
                .toList();

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 16,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A2138),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: searchController,
                      onChanged: (_) => setSheetState(() {}),
                      style: const TextStyle(color: Color(0xFF1E243B)),
                      decoration: const InputDecoration(
                        hintText: 'Search language...',
                        hintStyle: TextStyle(color: Color(0xFF8A93AD)),
                        prefixIcon: Icon(Icons.search_rounded),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 340,
                      child: ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final language = filtered[index];
                          final locale = LanguageCatalog.localeOf(language);
                          final isSelected = language == initialValue;
                          return ListTile(
                            dense: true,
                            title: Text(
                              language,
                              style: const TextStyle(
                                color: Color(0xFF20273F),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            subtitle: Text(
                              locale,
                              style: const TextStyle(color: Color(0xFF6F7894)),
                            ),
                            trailing: isSelected
                                ? const Icon(Icons.check_circle, color: Color(0xFF2AA86F))
                                : null,
                            onTap: () => Navigator.of(context).pop(language),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMicButton(bool isListening) {
    return Center(
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          final t = _pulseController.value;
          final pulseScale = isListening ? 1 + (t * 0.06) : 1.0;
          final ringOpacity = isListening ? (0.28 + (0.2 * t)) : 0.12;
          return Transform.scale(
            scale: pulseScale,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 154,
                  height: 154,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF5F8BFF).withValues(alpha: ringOpacity * 0.45),
                  ),
                ),
                Container(
                  width: 134,
                  height: 134,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF4A73F2).withValues(alpha: ringOpacity),
                  ),
                ),
                child!,
              ],
            ),
          );
        },
        child: GestureDetector(
          onTap: _toggleListening,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
            width: 116,
            height: 116,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFF53B2FF), Color(0xFF4A54F6)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(color: const Color(0xFFE8ECFF), width: 5),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF6D7FFF).withValues(alpha: isListening ? 0.46 : 0.22),
                  blurRadius: isListening ? 26 : 14,
                  spreadRadius: isListening ? 2 : 0,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Icon(
              isListening ? Icons.stop_rounded : Icons.mic_rounded,
              color: Colors.white,
              size: 46,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextCard({required String title, required String value}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF162343),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF2A3A66)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Color(0xFF90A9DF),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 15, height: 1.4, color: Color(0xFFE7EEFF)),
          ),
        ],
      ),
    );
  }

  Widget _buildWaveform() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, _) {
        if (!_isListening) {
          return SizedBox(
            height: 42,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                28,
                (_) => Container(
                  width: 3.2,
                  height: 10,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF7A8EF2).withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          );
        }

        final t = _pulseController.value * 2 * math.pi;
        return SizedBox(
          height: 42,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(28, (index) {
              final phase = t + (index * 0.42);
              final voiceBoost = (_soundLevel * 18);
              final dynamicPart = (math.sin(phase).abs() * (6 + voiceBoost));
              final barHeight = 8 + dynamicPart;
              return Container(
                width: 3.2,
                height: barHeight,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF7A8EF2).withValues(
                    alpha: (0.35 + (dynamicPart / 30)).clamp(0.25, 0.95),
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
              );
            }),
          ),
        );
      },
    );
  }

  Widget _buildPlayTranslatedButton() {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4F98FF), Color(0xFF5860F7)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: ElevatedButton.icon(
        onPressed: _translatedText.isEmpty
            ? null
            : () async {
                final outputLocale = LanguageCatalog.localeOf(_outputLanguage);
                await _ttsService.speak(text: _translatedText, locale: outputLocale);
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        ),
        icon: const Icon(Icons.play_arrow_rounded, color: Colors.white),
        label: const Text(
          'Play translated voice',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildLanguageHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF162343),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2A3A66)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _langChip(
              'Speaking',
              _inputLanguage,
              onTap: () async {
                final selected = await _showLanguagePicker(
                  initialValue: _inputLanguage,
                  title: 'Input Language',
                );
                if (selected != null && mounted) {
                  setState(() => _inputLanguage = selected);
                }
              },
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Icon(Icons.swap_horiz_rounded, color: Color(0xFF86A2DC)),
          ),
          Expanded(
            child: _langChip(
              'Listening',
              _outputLanguage,
              onTap: () async {
                final selected = await _showLanguagePicker(
                  initialValue: _outputLanguage,
                  title: 'Output Language',
                );
                if (selected != null && mounted) {
                  setState(() => _outputLanguage = selected);
                }
              },
            ),
          ),
          IconButton(
            onPressed: _swapLanguages,
            icon: const Icon(Icons.sync_rounded, color: Color(0xFFB7CBF7)),
            tooltip: 'Swap languages',
          ),
        ],
      ),
    );
  }

  Widget _langChip(String title, String value, {required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF1D2C57),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(color: Color(0xFF89A1D9), fontSize: 11),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFFE7EEFF),
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentSection() {
    final items = _history.take(2).toList();
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent',
          style: TextStyle(color: Color(0xFF93ACE1), fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        ...items.map(
          (item) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF121E3B),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF27365E)),
            ),
            child: Text(
              item.translatedText,
              style: const TextStyle(color: Color(0xFFDFE9FF), fontSize: 13),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHistorySection() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Translated Session History',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1D3557),
                    fontSize: 16,
                  ),
                ),
              ),
              if (_history.isNotEmpty)
                TextButton.icon(
                  onPressed: _clearHistory,
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('Clear'),
                ),
            ],
          ),
          if (_history.isEmpty)
            const Text(
              'No translated sessions yet.',
              style: TextStyle(color: Colors.black54),
            )
          else
            ..._history.map(
              (item) => Container(
                margin: const EdgeInsets.only(top: 10),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7FAFF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFD9E6FA)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${item.inputLanguage} -> ${item.outputLanguage}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF3566A8),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Original: ${item.originalText}',
                      style: const TextStyle(fontSize: 13.5),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Translated: ${item.translatedText}',
                      style: const TextStyle(fontSize: 13.5),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: OutlinedButton.icon(
                        onPressed: () => _replayHistory(item),
                        icon: const Icon(Icons.volume_up_rounded, size: 18),
                        label: const Text('Replay'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
