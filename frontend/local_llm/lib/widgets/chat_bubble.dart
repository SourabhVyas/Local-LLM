import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../utils/markdown_extensions.dart';

/// Widget for rendering a single chat message bubble
class ChatBubble extends StatelessWidget {
  final String content;
  final bool isUser;
  final bool isStreaming;

  const ChatBubble({
    Key? key,
    required this.content,
    required this.isUser,
    this.isStreaming = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: () {
          Clipboard.setData(ClipboardData(text: content));
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Copied to clipboard'),
              duration: Duration(seconds: 1),
              behavior: SnackBarBehavior.floating,
              width: 200,
            ),
          );
        },
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
          ),
          decoration: BoxDecoration(
            color: isUser
                ? Colors.tealAccent.withOpacity(0.15)
                : const Color(0xFF2A2A2A),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(isUser ? 16 : 4),
              bottomRight: Radius.circular(isUser ? 4 : 16),
            ),
            border: isUser
                ? Border.all(color: Colors.tealAccent.withOpacity(0.3))
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              isUser
                  ? SelectableText(
                      content,
                      style: const TextStyle(
                        color: Colors.tealAccent,
                        fontSize: 15,
                        height: 1.5,
                      ),
                    )
                  : _buildAssistantContent(content),
              if (isStreaming)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.5,
                      color: Colors.tealAccent.withOpacity(0.6),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAssistantContent(String content) {
    // Split content into blocks — math blocks and markdown blocks
    final parts = <Widget>[];
    final blockMath = RegExp(r'\$\$(.+?)\$\$', dotAll: true);
    int lastEnd = 0;

    for (final match in blockMath.allMatches(content)) {
      if (match.start > lastEnd) {
        parts.add(
          _buildMarkdownWithInlineMath(content.substring(lastEnd, match.start)),
        );
      }

      parts.add(
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Center(
            child: Math.tex(
              match.group(1)!,
              textStyle: const TextStyle(color: Colors.white, fontSize: 16),
              onErrorFallback: (err) => Text(
                match.group(1)!,
                style: const TextStyle(color: Colors.redAccent),
              ),
            ),
          ),
        ),
      );

      lastEnd = match.end;
    }

    if (lastEnd < content.length) {
      parts.add(_buildMarkdownWithInlineMath(content.substring(lastEnd)));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: parts,
    );
  }

  Widget _buildMarkdownWithInlineMath(String content) {
    // Replace inline $...$ with placeholder, render markdown,
    // then inject math back via RichText
    final mathMatches = <String>[];
    final placeholder = '___MATH___';

    final processed = content.replaceAllMapped(RegExp(r'\$(.+?)\$'), (match) {
      mathMatches.add(match.group(1)!);
      return placeholder;
    });

    if (mathMatches.isEmpty) {
      return MarkdownBody(
        data: content,
        selectable: true,
        builders: {'code': CodeBlockBuilder()},
        styleSheet: getMarkdownStyleSheet(),
      );
    }

    // Has inline math — use RichText with mixed spans
    final baseStyle = const TextStyle(
      color: Colors.white,
      fontSize: 15,
      height: 1.5,
    );

    final parts = processed.split(placeholder);
    final spans = <InlineSpan>[];

    for (int i = 0; i < parts.length; i++) {
      if (parts[i].isNotEmpty) {
        spans.add(TextSpan(text: parts[i], style: baseStyle));
      }
      if (i < mathMatches.length) {
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Math.tex(
              mathMatches[i],
              textStyle: baseStyle,
              onErrorFallback: (err) => Text(
                mathMatches[i],
                style: baseStyle.copyWith(color: Colors.redAccent),
              ),
            ),
          ),
        );
      }
    }

    return SelectableText.rich(TextSpan(children: spans));
  }
}
