import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

typedef OnStreamChunk = void Function(String chunk);

/// Service for handling chat API communication
class ChatService {
  http.Client? _activeClient;

  http.Client? get activeClient => _activeClient;

  /// Sends a message to the backend and streams the response
  Future<String> sendMessage(
    String userMessage, {
    required OnStreamChunk onChunk,
  }) async {
    String streamingContent = '';

    final body = jsonEncode({
      'messages': [
        {'role': 'user', 'content': userMessage},
      ],
    });

    try {
      _activeClient = http.Client();
      final request = http.Request(
        'POST',
        Uri.parse('http://localhost:8081/chat'),
      );
      request.headers['Content-Type'] = 'application/json';
      request.body = body;

      final response = await _activeClient!.send(request);
      final stream = response.stream.transform(utf8.decoder);

      await for (final chunk in stream) {
        final lines = chunk.split('\n');
        for (final line in lines) {
          if (line.startsWith('data: ') && line != 'data: [DONE]') {
            try {
              final json = jsonDecode(line.substring(6));
              final delta = json['choices'][0]['delta'];
              if (delta['content'] != null) {
                final content = delta['content'] as String;
                streamingContent += content;
                onChunk(content);
              }
            } catch (_) {}
          }
        }
      }

      return streamingContent;
    } catch (e) {
      rethrow;
    }
  }

  /// Stops the current streaming request
  void stopStreaming() {
    _activeClient?.close();
    _activeClient = null;
  }

  /// Clears the chat history on the backend
  Future<void> clearChat() async {
    try {
      await http.post(Uri.parse('http://localhost:8081/clear'));
    } catch (_) {}
  }

  /// Applies settings to the backend
  Future<void> applySettings({
    required double temperature,
    required String systemPrompt,
  }) async {
    final body = jsonEncode({
      'temperature': temperature,
      'system_prompt': systemPrompt,
    });
    try {
      await http.post(
        Uri.parse('http://localhost:8081/settings'),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );
    } catch (_) {}
  }
}
