import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

abstract final class NoteFormat {
  static const heading = '# ';
  static const bullet = '• ';
  static const bold = '**';

  static final _boldText = RegExp(r'\*\*(.+?)\*\*');

  static String plain(String text) {
    return text
        .split('\n')
        .map(
          (line) =>
              line.startsWith(heading) ? line.substring(heading.length) : line,
        )
        .join('\n')
        .replaceAllMapped(_boldText, (match) => match[1]!);
  }

  static TextSpan build(
    String text, {
    required TextStyle style,
    required bool showMarks,
  }) {
    final markStyle = TextStyle(color: style.color?.withValues(alpha: 0.35));
    final lines = text.split('\n');
    return TextSpan(
      style: style,
      children: [
        for (final (index, line) in lines.indexed) ...[
          if (index > 0) const TextSpan(text: '\n'),
          if (line.startsWith(heading))
            TextSpan(
              style: TextStyle(
                fontSize: (style.fontSize ?? 16) * 1.2,
                fontWeight: FontWeight.w800,
              ),
              children: [
                if (showMarks) TextSpan(text: heading, style: markStyle),
                ..._words(line.substring(heading.length), showMarks, markStyle),
              ],
            )
          else
            ..._words(line, showMarks, markStyle),
        ],
      ],
    );
  }

  static List<TextSpan> _words(
    String line,
    bool showMarks,
    TextStyle markStyle,
  ) {
    final mark = TextSpan(text: bold, style: markStyle);
    final spans = <TextSpan>[];
    var end = 0;
    for (final match in _boldText.allMatches(line)) {
      spans.addAll([
        TextSpan(text: line.substring(end, match.start)),
        if (showMarks) mark,
        TextSpan(
          text: match[1],
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        if (showMarks) mark,
      ]);
      end = match.end;
    }
    return spans..add(TextSpan(text: line.substring(end)));
  }

  static TextEditingValue toggleBold(TextEditingValue value) {
    final TextEditingValue(:text) = value;
    final selection = _selectionOf(value);
    final before = selection.textBefore(text);
    final inside = selection.textInside(text);
    final after = selection.textAfter(text);
    final isBold = before.endsWith(bold) && after.startsWith(bold);
    final shift = isBold ? -bold.length : bold.length;
    return TextEditingValue(
      text: isBold
          ? before.substring(0, before.length - bold.length) +
                inside +
                after.substring(bold.length)
          : '$before$bold$inside$bold$after',
      selection: TextSelection(
        baseOffset: selection.start + shift,
        extentOffset: selection.end + shift,
      ),
    );
  }

  static TextEditingValue toggleLine(TextEditingValue value, String mark) {
    final TextEditingValue(:text) = value;
    final selection = _selectionOf(value);
    final start = selection.start == 0
        ? 0
        : text.lastIndexOf('\n', selection.start - 1) + 1;
    final rest = text.substring(start);
    final other = mark == heading ? bullet : heading;
    final current = [mark, other].where(rest.startsWith).firstOrNull;
    final added = current == mark ? '' : mark;
    final shift = added.length - (current?.length ?? 0);
    int move(int offset) => (offset + shift).clamp(start, text.length + shift);
    return TextEditingValue(
      text:
          text.substring(0, start) +
          added +
          rest.substring(current?.length ?? 0),
      selection: TextSelection(
        baseOffset: move(selection.start),
        extentOffset: move(selection.end),
      ),
    );
  }

  static TextSelection _selectionOf(TextEditingValue value) {
    return value.selection.isValid
        ? value.selection
        : TextSelection.collapsed(offset: value.text.length);
  }
}

class NoteTextController extends TextEditingController {
  NoteTextController({super.text});

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    required bool withComposing,
    TextStyle? style,
  }) {
    return NoteFormat.build(
      text,
      style: style ?? const TextStyle(),
      showMarks: true,
    );
  }
}

class BulletFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final cursor = newValue.selection.baseOffset;
    final hasNewLine =
        newValue.text.length == oldValue.text.length + 1 &&
        newValue.selection.isCollapsed &&
        cursor > 0 &&
        newValue.text[cursor - 1] == '\n';
    if (!hasNewLine) return newValue;

    final before = newValue.text.substring(0, cursor - 1);
    final after = newValue.text.substring(cursor);
    final start = before.lastIndexOf('\n') + 1;
    final line = before.substring(start);
    if (!line.startsWith(NoteFormat.bullet)) return newValue;

    final kept = line == NoteFormat.bullet
        ? before.substring(0, start)
        : '$before\n${NoteFormat.bullet}';
    return TextEditingValue(
      text: '$kept$after',
      selection: TextSelection.collapsed(offset: kept.length),
    );
  }
}
