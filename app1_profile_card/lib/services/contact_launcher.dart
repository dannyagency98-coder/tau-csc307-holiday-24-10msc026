import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/student.dart';

abstract final class ContactLauncher {
  static Uri email(Student student) {
    return Uri(scheme: 'mailto', path: student.email);
  }

  static Uri phone(Student student) {
    final number = student.phone.replaceAll(RegExp('[^0-9+]'), '');
    return Uri(scheme: 'tel', path: number);
  }

  static Uri github(Student student) {
    return Uri.https('github.com', student.github);
  }

  static Future<bool> open(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on PlatformException {
      return false;
    }
  }
}
