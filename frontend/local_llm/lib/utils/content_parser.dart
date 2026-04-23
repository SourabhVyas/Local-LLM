import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';

/// Utility class for parsing and processing content with math and formatting
class ContentParser {
  /// Parses mixed content (text + math) and returns inline spans
  static List<InlineSpan> parseMixedContent(
    String content,
    TextStyle baseStyle,
  ) {
    final spans = <InlineSpan>[];

    // Match block math $$...$$ first, then inline $...$
    final pattern = RegExp(r'\$\$(.+?)\$\$|\$(.+?)\$', dotAll: true);
    int lastEnd = 0;

    for (final match in pattern.allMatches(content)) {
      if (match.start > lastEnd) {
        spans.add(
          TextSpan(
            text: content.substring(lastEnd, match.start),
            style: baseStyle,
          ),
        );
      }

      final mathContent = match.group(1) ?? match.group(2) ?? '';
      final isBlock = match.group(1) != null;

      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isBlock ? 0 : 2,
              vertical: isBlock ? 4 : 0,
            ),
            child: Math.tex(
              mathContent,
              textStyle: baseStyle.copyWith(fontSize: isBlock ? 16 : 15),
              onErrorFallback: (err) => Text(
                mathContent,
                style: baseStyle.copyWith(color: Colors.redAccent),
              ),
            ),
          ),
        ),
      );

      lastEnd = match.end;
    }

    if (lastEnd < content.length) {
      spans.add(TextSpan(text: content.substring(lastEnd), style: baseStyle));
    }

    return spans;
  }

  /// Process content to replace caret notation with HTML superscript
  static String processContent(String content) {
    return content.replaceAllMapped(
      RegExp(r'\^(\w+)'),
      (match) => '<sup>${match.group(1)}</sup>',
    );
  }
}
