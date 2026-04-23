import 'package:flutter/material.dart';
import 'chat_screen.dart';

/// Main application widget
class LocalLlmApp extends StatelessWidget {
  const LocalLlmApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'local_llm',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        colorScheme: ColorScheme.dark(
          primary: Colors.tealAccent,
          surface: const Color(0xFF1E1E1E),
        ),
        scaffoldBackgroundColor: const Color(0xFF121212),
      ),
      home: const ChatScreen(),
    );
  }
}
