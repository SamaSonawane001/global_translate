import 'package:flutter/material.dart';
import '../services/voice_session_storage_service.dart';

class VoiceSettingsScreen extends StatefulWidget {
  const VoiceSettingsScreen({
    super.key,
    required this.languages,
    required this.currentInputLanguage,
    required this.currentOutputLanguage,
  });

  final List<String> languages;
  final String currentInputLanguage;
  final String currentOutputLanguage;

  @override
  State<VoiceSettingsScreen> createState() => _VoiceSettingsScreenState();
}

class _VoiceSettingsScreenState extends State<VoiceSettingsScreen> {
  final VoiceSessionStorageService _storageService = VoiceSessionStorageService();
  late String _inputLanguage;
  late String _outputLanguage;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _inputLanguage = widget.currentInputLanguage;
    _outputLanguage = widget.currentOutputLanguage;
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    await _storageService.saveDefaultLanguages(
      inputLanguage: _inputLanguage,
      outputLanguage: _outputLanguage,
    );
    if (!mounted) return;
    setState(() => _isSaving = false);
    Navigator.of(context).pop({
      'inputLanguage': _inputLanguage,
      'outputLanguage': _outputLanguage,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Voice Settings')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSearchableSelector(
              label: 'Default Input Language',
              value: _inputLanguage,
              onChanged: (value) => setState(() => _inputLanguage = value),
            ),
            const SizedBox(height: 12),
            _buildSearchableSelector(
              label: 'Default Output Language',
              value: _outputLanguage,
              onChanged: (value) => setState(() => _outputLanguage = value),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _isSaving ? null : _save,
              icon: _isSaving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_rounded),
              label: const Text('Save Defaults'),
            ),
            const SizedBox(height: 8),
            const Text(
              'These defaults are applied whenever you open voice translator.',
              style: TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchableSelector({
    required String label,
    required String value,
    required ValueChanged<String> onChanged,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () async {
        final selected = await _showPicker(label: label, selected: value);
        if (selected != null) onChanged(selected);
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

  Future<String?> _showPicker({
    required String label,
    required String selected,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        final searchController = TextEditingController();
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final query = searchController.text.trim().toLowerCase();
            final filtered = widget.languages
                .where((language) => language.toLowerCase().contains(query))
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
                      label,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: searchController,
                      onChanged: (_) => setSheetState(() {}),
                      decoration: const InputDecoration(
                        hintText: 'Search language...',
                        prefixIcon: Icon(Icons.search_rounded),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 320,
                      child: ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (_, index) {
                          final language = filtered[index];
                          return ListTile(
                            title: Text(language),
                            trailing: language == selected
                                ? const Icon(Icons.check_circle, color: Colors.green)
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
}
