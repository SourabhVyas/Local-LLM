import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../services/backend_service.dart';
import '../services/chat_service.dart';
import 'chat_bubble.dart';
import 'chat_input.dart';
import 'settings_dialog.dart';

import 'package:window_manager/window_manager.dart';

/// Main chat screen widget
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with WindowListener {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];

  late BackendService _backendService;
  late ChatService _chatService;

  bool _isLoading = false;
  String _streamingContent = '';

  double _temperature = 0.7;
    String _systemPrompt =
      "You are local_llm, a sharp and friendly personal assistant. Be concise and direct. Use latex for math and markdown for formatting when appropriate.";

  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
    _backendService = BackendService();
    _chatService = ChatService();
    _startBackends().then((_) => _clearChat());
  }

  Future<void> _startBackends() async {
    await _backendService.startBackends();
  }

  @override
  void dispose() {
    _backendService.stopBackends();
    _controller.dispose();
    _scrollController.dispose();
    windowManager.removeListener(this);
    super.dispose();
  }

  @override
  void onWindowClose() async {
    _backendService.stopBackends();
    await windowManager.destroy();
  }

  Future<void> _sendMessage(String content) async {
    if (content.trim().isEmpty || _isLoading) return;

    setState(() {
      _messages.add(ChatMessage(content: content, isUser: true));
      _isLoading = true;
      _streamingContent = '';
    });

    _controller.clear();
    _scrollToBottom();

    try {
      final responseContent = await _chatService.sendMessage(
        content,
        onChunk: (chunk) {
          setState(() {
            _streamingContent += chunk;
          });
          _scrollToBottom();
        },
      );

      if (responseContent.isNotEmpty) {
        setState(() {
          _messages.add(ChatMessage(content: responseContent, isUser: false));
          _streamingContent = '';
        });
      }
    } catch (e) {
      // If we stopped intentionally, content is already saved in _stopGeneration
      // Only show error if it wasn't a deliberate stop
      if (_chatService.activeClient != null) {
        if (_streamingContent.isNotEmpty) {
          setState(() {
            _messages.add(
              ChatMessage(content: _streamingContent, isUser: false),
            );
            _streamingContent = '';
          });
        } else {
          setState(() {
            _messages.add(
              ChatMessage(
                content: 'Error: could not reach backend.',
                isUser: false,
              ),
            );
          });
        }
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }

    _scrollToBottom();
  }

  void _stopGeneration() {
    _chatService.stopStreaming();
    if (_streamingContent.isNotEmpty) {
      setState(() {
        _messages.add(ChatMessage(content: _streamingContent, isUser: false));
        _streamingContent = '';
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _clearChat() async {
    await _chatService.clearChat();
    setState(() {
      _messages.clear();
      _streamingContent = '';
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _openSettings() {
    showDialog(
      context: context,
      builder: (context) => SettingsDialog(
        initialTemperature: _temperature,
        initialSystemPrompt: _systemPrompt,
        onApply: (temperature, systemPrompt) {
          setState(() {
            _temperature = temperature;
            _systemPrompt = systemPrompt;
          });
          _applySettings();
        },
      ),
    );
  }

  Future<void> _applySettings() async {
    await _chatService.applySettings(
      temperature: _temperature,
      systemPrompt: _systemPrompt,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('local_llm', style: TextStyle(color: Colors.tealAccent)),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune, color: Colors.white54),
            tooltip: 'Settings',
            onPressed: _openSettings,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.white54),
            tooltip: 'Clear chat',
            onPressed: _isLoading ? null : _clearChat,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount:
                  _messages.length + (_streamingContent.isNotEmpty ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length && _streamingContent.isNotEmpty) {
                  return ChatBubble(
                    content: _streamingContent,
                    isUser: false,
                    isStreaming: true,
                  );
                }
                final msg = _messages[index];
                return ChatBubble(content: msg.content, isUser: msg.isUser);
              },
            ),
          ),
          ChatInput(
            controller: _controller,
            isLoading: _isLoading,
            onSend: _sendMessage,
            onStop: _stopGeneration,
          ),
        ],
      ),
    );
  }
}
