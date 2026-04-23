import 'package:flutter/material.dart';

/// Widget for chat message input with send button
class ChatInput extends StatelessWidget {
  final TextEditingController controller;
  final bool isLoading;
  final Function(String) onSend;
  final Function() onStop;

  const ChatInput({
    Key? key,
    required this.controller,
    required this.isLoading,
    required this.onSend,
    required this.onStop,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        color: Color(0xFF1E1E1E),
        border: Border(top: BorderSide(color: Color(0xFF2A2A2A))),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              style: const TextStyle(color: Colors.white),
              maxLines: 5,
              minLines: 1,
              decoration: InputDecoration(
                hintText: 'Message local_llm... (Shift+Enter for new line)',
                hintStyle: const TextStyle(color: Colors.white38),
                filled: true,
                fillColor: const Color(0xFF2A2A2A),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
              enabled: !isLoading,
              onSubmitted: isLoading ? null : onSend,
              textInputAction: TextInputAction.send,
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: isLoading ? onStop : () => onSend(controller.text),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isLoading
                    ? Colors.redAccent.withOpacity(0.15)
                    : Colors.tealAccent.withOpacity(0.2),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isLoading ? Colors.redAccent : Colors.tealAccent,
                ),
              ),
              child: Icon(
                isLoading ? Icons.stop : Icons.send,
                color: isLoading ? Colors.redAccent : Colors.tealAccent,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
