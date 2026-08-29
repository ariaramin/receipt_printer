import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Lightweight line highlighting; source text is never parsed or executed.
TextSpan highlightCodeLine(String line, ColorScheme colors) {
  final spans = <TextSpan>[];
  var offset = 0;
  for (final match in _tokens.allMatches(line)) {
    if (match.start > offset) {
      spans.add(TextSpan(text: line.substring(offset, match.start)));
    }
    spans.add(
      TextSpan(
        text: match.group(0),
        style: TextStyle(
          color: switch (match) {
            _ when match.group(1) != null => colors.onSurfaceVariant,
            _ when match.group(2) != null => colors.tertiary,
            _ when match.group(3) != null => colors.secondary,
            _ => colors.primary,
          },
        ),
      ),
    );
    offset = match.end;
  }
  spans.add(TextSpan(text: line.substring(offset)));
  return TextSpan(children: spans);
}

final _tokens = RegExp(
  r'''(//.*)|("(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*')|(\b(?:0x[0-9A-Fa-f]+|\d+(?:\.\d+)?)\b)|\b(?:Receipt\w+|Color|TextStyle|FontWeight|TextAlign|const|true|false|null)\b''',
);

class GallerySourceView extends StatelessWidget {
  const GallerySourceView({required this.lines, super.key});
  final List<String> lines;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final colors = Theme.of(context).colorScheme;
      final longest = lines.fold(
        0,
        (length, line) => math.max(length, line.length),
      );
      final width = math.max(
        box.maxWidth,
        longest * MediaQuery.textScalerOf(context).scale(7.4) + 40,
      );
      return SelectionArea(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: width,
            height: box.maxHeight,
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: lines.length,
              itemBuilder: (_, index) => Text.rich(
                highlightCodeLine(lines[index], colors),
                softWrap: false,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  height: 1.6,
                  color: colors.onSurface,
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
