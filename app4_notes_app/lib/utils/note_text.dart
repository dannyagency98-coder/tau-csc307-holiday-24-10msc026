import '../models/checklist_item.dart';
import 'note_format.dart';

int countWords(String text) {
  return RegExp(r'[^\s#•*]+\S*').allMatches(text).length;
}

String formatWordCount(int count) => count == 1 ? '1 word' : '$count words';

String noteAsText({
  required String title,
  required String body,
  required List<ChecklistItem> checklist,
}) {
  return [
    title,
    if (body.isNotEmpty) NoteFormat.plain(body),
    for (final item in checklist) '${item.isDone ? '☑' : '☐'} ${item.text}',
  ].join('\n');
}
