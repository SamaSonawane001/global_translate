import 'package:flutter/material.dart';
import '../data/language_catalog.dart';
import '../services/api_service.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String _selectedLanguage = 'English';
  bool _isAiTyping = false;
  String _errorMessage = '';

  final List<_ChatMessage> _messages = [];

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    _messageController.clear();
    setState(() => _errorMessage = '');

    setState(() {
      _messages.add(
        _ChatMessage(
          senderId: 'me',
          originalText: text,
          translatedText: _selectedLanguage,
          isAi: false,
          timeLabel: _timeLabel(),
        ),
      );
      _isAiTyping = true;
    });
    _scrollToBottom();

    try {
      final reply = await _apiService.aiChat(message: text, language: _selectedLanguage);
      if (!mounted) return;
      setState(() {
        _messages.add(
          _ChatMessage(
            senderId: 'ai',
            originalText: reply,
            translatedText: _selectedLanguage,
            isAi: true,
            timeLabel: _timeLabel(),
          ),
        );
        _isAiTyping = false;
      });
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isAiTyping = false;
        _errorMessage = e.toString();
      });
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 80,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070D1D),
      appBar: AppBar(
        title: const Text(
          'Chat',
          style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFFE4ECFF)),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF070D1D),
        foregroundColor: const Color(0xFFB9CAEE),
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0D1631), Color(0xFF060B19)],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                itemCount: _messages.length + (_isAiTyping ? 1 : 0),
                itemBuilder: (context, index) {
                  if (_isAiTyping && index == _messages.length) {
                    return const Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.all(8),
                        child: Text(
                          'AI is typing...',
                          style: TextStyle(color: Color(0xFFA2B4DF), fontSize: 12),
                        ),
                      ),
                    );
                  }
                  final item = _messages[index];
                  final isMine = item.senderId == 'me';
                  return Align(
                    alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.fromLTRB(10, 8, 10, 7),
                      constraints: const BoxConstraints(maxWidth: 215),
                      decoration: BoxDecoration(
                        color: isMine ? const Color(0xFF5962F2) : const Color(0xFF172548),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isMine ? const Color(0xFF7F8BFF) : const Color(0xFF2B3C69),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.originalText,
                            style: TextStyle(
                              color: isMine ? Colors.white : const Color(0xFFE6EEFF),
                              fontSize: 13,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.translatedText,
                            style: TextStyle(
                              fontSize: 10.5,
                              color: isMine ? Colors.white70 : const Color(0xFF91A5D6),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              item.timeLabel,
                              style: TextStyle(
                                fontSize: 9.5,
                                color: isMine ? Colors.white70 : const Color(0xFF8EA2D4),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            if (_errorMessage.isNotEmpty)
              Container(
                width: double.infinity,
                color: const Color(0xFF3A1A23),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.error_outline, size: 16, color: Color(0xFFFFB8C8)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _errorMessage,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Color(0xFFFFB8C8), fontSize: 12.5),
                      ),
                    ),
                  ],
                ),
              ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: const Color(0xFF172548),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFF2B3C69)),
                      ),
                      child: const Icon(Icons.add, size: 18, color: Color(0xFF8EA2D4)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        minLines: 1,
                        maxLines: 1,
                        style: const TextStyle(color: Color(0xFFE6EEFF)),
                        decoration: InputDecoration(
                          hintText: 'Type message...',
                          hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF8EA2D4)),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          filled: true,
                          fillColor: const Color(0xFF172548),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(color: Color(0xFF2B3C69)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(color: Color(0xFF2B3C69)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(color: Color(0xFF5B82FF)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    CircleAvatar(
                      radius: 17,
                      backgroundColor: const Color(0xFF5962F2),
                      child: IconButton(
                        onPressed: _send,
                        icon: const Icon(Icons.send_rounded, color: Colors.white, size: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _timeLabel() {
    final now = DateTime.now();
    final hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final minute = now.minute.toString().padLeft(2, '0');
    final suffix = now.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $suffix';
  }
}

class _ChatMessage {
  _ChatMessage({
    required this.senderId,
    required this.originalText,
    required this.translatedText,
    required this.isAi,
    required this.timeLabel,
  });

  final String senderId;
  final String originalText;
  final String translatedText;
  final bool isAi;
  final String timeLabel;
}
