import '../models/student.dart';

String toVCard(Student student) {
  return [
    'BEGIN:VCARD',
    'VERSION:3.0',
    'N:;${_escape(student.fullName)};;;',
    'FN:${_escape(student.fullName)}',
    'TITLE:${_escape('${student.department}, ${student.level}')}',
    'TEL;TYPE=CELL:${student.phone.replaceAll(' ', '')}',
    'EMAIL:${student.email.trim()}',
    'URL:https://github.com/${student.github.trim()}',
    'END:VCARD',
  ].join('\n');
}

String _escape(String value) {
  return value
      .trim()
      .replaceAll(r'\', r'\\')
      .replaceAll(',', r'\,')
      .replaceAll(';', r'\;')
      .replaceAll('\n', r'\n');
}
